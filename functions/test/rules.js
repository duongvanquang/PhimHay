'use strict';
// Thử quy tắc Firestore cho chuyển khoản duyệt tay (không cần Cloud Functions):
//   cd functions && npm run test:rules
const assert = require('node:assert');

const P = 'demo-phimhay';
const ROOT = `projects/${P}/databases/(default)/documents`;
const DB = `http://127.0.0.1:8080/v1/${ROOT}`;
const PRICE = 49000;
const PRODUCT = 'phimhay_remove_ads';

const json = async (r) => ({ status: r.status, body: await r.json().catch(() => null) });
const signUp = async (email) =>
  (
    await json(
      await fetch('http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=x', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ email, password: 'mat-khau-thu', returnSecureToken: true }),
      }),
    )
  ).body;
const str = (v) => ({ stringValue: v });
const int = (v) => ({ integerValue: String(v) });
const now = (fieldPath) => ({ fieldPath, setToServerValue: 'REQUEST_TIME' });

/** Ghi nhiều tài liệu một lần (như transaction/batch của app). */
const commit = async (token, writes) =>
  (
    await json(
      await fetch(`${DB}:commit`, {
        method: 'POST',
        headers: { authorization: `Bearer ${token}`, 'content-type': 'application/json' },
        body: JSON.stringify({ writes }),
      }),
    )
  ).status;
const create = (path, fields, transforms = []) => ({
  update: { name: `${ROOT}/${path}`, fields },
  updateTransforms: transforms,
  currentDocument: { exists: false },
});
const patch = (path, fields, transforms = []) => ({
  update: { name: `${ROOT}/${path}`, fields },
  updateMask: { fieldPaths: Object.keys(fields) },
  updateTransforms: transforms,
  currentDocument: { exists: true },
});
const get = async (token, path) =>
  (await fetch(`${DB}/${path}`, { headers: { authorization: `Bearer ${token}` } })).status;
const list = async (token, collection) =>
  (await fetch(`${DB}/${collection}`, { headers: { authorization: `Bearer ${token}` } })).status;

/** Người mua tạo đơn đúng mẫu (như app). */
const order = (user, code, over = {}) =>
  create(
    `bankOrders/${code}`,
    {
      uid: str(user.localId),
      email: str(user.email),
      productId: str(PRODUCT),
      amount: int(PRICE),
      status: str('pending'),
      ...over,
    },
    [now('createdAt')],
  );
/** Admin duyệt: đơn → paid, tạo purchases/bank_{mã} và premium/{người mua} cùng lúc. */
const approve = (admin, code, buyerUid) => [
  patch(`bankOrders/${code}`, { status: str('paid'), handledBy: str(admin.localId) }, [now('handledAt')]),
  create(`purchases/bank_${code}`, { uid: str(buyerUid), productId: str(PRODUCT), platform: str('bank') }, [
    now('createdAt'),
  ]),
  create(
    `premium/${buyerUid}`,
    { purchaseKey: str(`bank_${code}`), productId: str(PRODUCT), platform: str('bank') },
    [now('grantedAt')],
  ),
];

(async () => {
  const a = await signUp('a@thu.vn');
  const b = await signUp('b@thu.vn');
  const admin = await signUp('admin@thu.vn');
  // Chủ app tạo admins/{uid} bằng Firebase Console (ở đây: quyền quản trị emulator).
  assert.equal(await commit('owner', [create(`admins/${admin.localId}`, { name: str('chu app') })]), 200);

  // ===== Người mua tạo đơn =====
  assert.equal(await commit(a.idToken, [order(a, 'PHMAAAA2222')]), 200, 'tạo đơn đúng mẫu');
  assert.equal(await commit(a.idToken, [order(a, 'PHMAAAA3333', { amount: int(1000) })]), 403, 'sửa giá');
  assert.equal(await commit(a.idToken, [order(a, 'PHMAAAA4444', { productId: str('khac') })]), 403, 'gói lạ');
  assert.equal(await commit(a.idToken, [order(a, 'PHMAAAA5555', { status: str('paid') })]), 403, 'tự đánh dấu đã trả');
  assert.equal(await commit(a.idToken, [order(b, 'PHMAAAA6666')]), 403, 'tạo đơn hộ người khác');
  assert.equal(await commit(a.idToken, [order(a, 'LUMAAAA7777')]), 403, 'mã sai mẫu');
  // Ghi đè không điều kiện (như set() của app) lên đơn đã có = sửa đơn → bị chặn.
  const overwrite = { ...order(a, 'PHMAAAA2222') };
  delete overwrite.currentDocument;
  assert.equal(await commit(a.idToken, [overwrite]), 403, 'ghi đè đơn đã có');

  // Đọc đơn: chính chủ được, người khác không; chỉ admin xem danh sách.
  assert.equal(await get(a.idToken, 'bankOrders/PHMAAAA2222'), 200);
  assert.equal(await get(b.idToken, 'bankOrders/PHMAAAA2222'), 403);
  assert.equal(await list(a.idToken, 'bankOrders'), 403);
  assert.equal(await list(admin.idToken, 'bankOrders'), 200);

  // ===== Người mua tự duyệt / tự gỡ quảng cáo: bị chặn =====
  assert.equal(
    await commit(a.idToken, [patch('bankOrders/PHMAAAA2222', { status: str('paid'), handledBy: str(a.localId) }, [now('handledAt')])]),
    403,
    'người mua tự duyệt',
  );
  assert.equal(await commit(a.idToken, approve(a, 'PHMAAAA2222', a.localId)), 403, 'người mua tự duyệt cả gói');
  assert.equal(
    await commit(a.idToken, [
      create('purchases/bank_PHMAAAA2222', { uid: str(a.localId), productId: str(PRODUCT), platform: str('bank') }, [
        now('createdAt'),
      ]),
    ]),
    403,
    'người mua tự tạo giao dịch chuyển khoản',
  );
  assert.equal(await commit('owner', []), 200);
  assert.equal(await get(a.idToken, `premium/${a.localId}`), 404, 'chưa gỡ quảng cáo');

  // ===== Admin duyệt =====
  assert.equal(await commit(b.idToken, approve(b, 'PHMAAAA2222', a.localId)), 403, 'người thường duyệt');
  assert.equal(await commit(admin.idToken, approve(admin, 'PHMAAAA2222', b.localId)), 403, 'duyệt cho nhầm người');
  assert.equal(await commit(admin.idToken, approve(admin, 'PHMAAAA2222', a.localId)), 200, 'admin duyệt');
  assert.equal(await get(a.idToken, `premium/${a.localId}`), 200, 'người mua đã gỡ quảng cáo');
  assert.equal(await commit(admin.idToken, approve(admin, 'PHMAAAA2222', a.localId)), 403, 'duyệt lần hai');
  assert.equal(
    await commit(admin.idToken, [patch('bankOrders/PHMAAAA2222', { status: str('rejected'), handledBy: str(admin.localId) }, [now('handledAt')])]),
    403,
    'đổi đơn đã duyệt',
  );

  // Đã gỡ quảng cáo thì không tạo đơn mới được.
  assert.equal(await commit(a.idToken, [order(a, 'PHMAAAA8888')]), 403, 'đã gỡ mà còn tạo đơn');

  // ===== Admin từ chối =====
  assert.equal(await commit(b.idToken, [order(b, 'PHMBBBB2222')]), 200);
  assert.equal(
    await commit(admin.idToken, [patch('bankOrders/PHMBBBB2222', { status: str('rejected'), handledBy: str(admin.localId) }, [now('handledAt')])]),
    200,
    'admin từ chối',
  );
  assert.equal(await get(b.idToken, `premium/${b.localId}`), 404);

  // ===== Không ai tự thành admin =====
  assert.equal(await commit(b.idToken, [create(`admins/${b.localId}`, { name: str('gia') })]), 403);
  assert.equal(await get(b.idToken, `admins/${b.localId}`), 404);
  assert.equal(await get(admin.idToken, `admins/${admin.localId}`), 200);

  // ===== Mua qua App Store / Google Play vẫn như cũ =====
  const c = await signUp('c@thu.vn');
  assert.equal(
    await commit(c.idToken, [
      create('purchases/ios_99', { uid: str(c.localId), productId: str(PRODUCT), platform: str('ios') }, [now('createdAt')]),
      create(`premium/${c.localId}`, { purchaseKey: str('ios_99'), productId: str(PRODUCT), platform: str('ios') }, [
        now('grantedAt'),
      ]),
    ]),
    200,
    'gói mua qua store',
  );

  // ===== "Danh sách của tôi": users/{uid}/myList/{loại-mã} =====
  const mine = (user, key) => `users/${user.localId}/myList/${key}`;
  // Ghi như set() của app (tạo mới hoặc ghi đè).
  const setMovie = (user, key, over = {}, drop = []) => {
    const fields = {
      id: int(603),
      mediaType: str('movie'),
      title: str('Ma Trận'),
      originalTitle: str('The Matrix'),
      description: str('Mô tả'),
      rating: { doubleValue: 8.2 },
      releaseDate: str('1999-03-31'),
      genres: { arrayValue: { values: [str('Hành động')] } },
      runtimeMinutes: int(136),
      isAdult: { booleanValue: false },
      posterPath: str('/p.jpg'),
      backdropPath: str('/b.jpg'),
      savedAt: { timestampValue: '2026-12-02T01:00:00Z' },
      ...over,
    };
    for (const f of drop) delete fields[f];
    return { update: { name: `${ROOT}/${mine(user, key)}`, fields } };
  };
  const del = async (token, path) =>
    (await fetch(`${DB}/${path}`, { method: 'DELETE', headers: { authorization: `Bearer ${token}` } })).status;

  assert.equal(await commit(a.idToken, [setMovie(a, 'movie-603')]), 200, 'lưu phim vào danh sách của mình');
  assert.equal(
    await commit(a.idToken, [setMovie(a, 'tv-603', { mediaType: str('tv') }, ['releaseDate', 'posterPath'])]),
    200,
    'phim bộ, thiếu trường tùy chọn',
  );
  assert.equal(await commit(a.idToken, [setMovie(a, 'movie-603', { title: str('Ma Trận (1999)') })]), 200, 'lưu lại');
  assert.equal(await get(a.idToken, mine(a, 'movie-603')), 200, 'đọc danh sách của mình');
  assert.equal(await list(a.idToken, `users/${a.localId}/myList`), 200, 'xem cả danh sách của mình');

  assert.equal(await get(b.idToken, mine(a, 'movie-603')), 403, 'đọc danh sách người khác');
  assert.equal(await list(b.idToken, `users/${a.localId}/myList`), 403, 'xem danh sách người khác');
  assert.equal(await commit(b.idToken, [setMovie(a, 'movie-604', { id: int(604) })]), 403, 'ghi vào danh sách người khác');
  assert.equal(await del(b.idToken, mine(a, 'movie-603')), 403, 'xóa phim của người khác');

  assert.equal(await commit(a.idToken, [setMovie(a, 'movie-1')]), 403, 'khóa không khớp mã phim');
  assert.equal(await commit(a.idToken, [setMovie(a, 'tv-603')]), 403, 'khóa phim bộ nhưng loại phim lẻ');
  assert.equal(
    await commit(a.idToken, [setMovie(a, 'film-603', { mediaType: str('film') })]),
    403,
    'loại phim lạ',
  );
  assert.equal(await commit(a.idToken, [setMovie(a, 'movie-603', { id: str('603') })]), 403, 'mã phim sai kiểu');
  assert.equal(await commit(a.idToken, [setMovie(a, 'movie-603', { admin: str('x') })]), 403, 'trường lạ');
  assert.equal(await commit(a.idToken, [setMovie(a, 'movie-603', {}, ['title'])]), 403, 'thiếu tên phim');
  assert.equal(
    await commit(a.idToken, [setMovie(a, 'movie-603', { releaseDate: str('31/03/1999') })]),
    403,
    'ngày ra mắt sai mẫu',
  );
  assert.equal(
    await commit(a.idToken, [setMovie(a, 'movie-603', { savedAt: str('hôm nay') })]),
    403,
    'giờ lưu sai kiểu',
  );
  const anonymous = await fetch(`${DB}:commit`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ writes: [setMovie(a, 'movie-605', { id: int(605) })] }),
  });
  assert.equal(anonymous.status, 403, 'chưa đăng nhập');

  assert.equal(await del(a.idToken, mine(a, 'movie-603')), 200, 'bỏ lưu phim của mình');
  assert.equal(await get(a.idToken, mine(a, 'movie-603')), 404, 'đã bỏ lưu');

  console.log('OK: quy tắc chuyển khoản duyệt tay đúng hết.');
  console.log('OK: quy tắc "Danh sách của tôi" đúng hết.');
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
