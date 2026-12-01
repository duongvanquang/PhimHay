import 'dart:async';

// fake_async đi kèm flutter_test (cùng phiên bản với Flutter SDK).
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_2026/blocs/premium/premium_cubit.dart';
import 'package:flutter_2026/blocs/premium/premium_state.dart';
import 'package:flutter_2026/common/app_strings.dart';
import 'package:flutter_2026/services/premium_store.dart';

import '../fakes/fake_premium_repository.dart';
import '../fakes/fake_premium_store.dart';

const _price = '49.000 ₫';

/// Chờ các stream / Future giả chạy xong. Chạy trong [fakeTimeTest] nên đây là
/// thời gian giả: không tốn thời gian thật.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late FakePremiumRepository repo;
  late StreamController<String?> users;
  late FakePremiumStore store;
  late PremiumCubit cubit;

  Future<PremiumCubit> start({
    FakePremiumStore? withStore,
    String? user = 'u1',
  }) async {
    store = withStore ?? FakePremiumStore();
    cubit = PremiumCubit(
      store: store,
      repository: repo,
      userIds: users.stream,
      initialUserId: user,
    );
    await cubit.init();
    await _settle();
    return cubit;
  }

  /// Chạy cả test (kể cả dọn dẹp) trong thời gian giả ([FakeAsync]).
  ///
  /// Không chờ đồng hồ thật: khi chạy cả bộ test mà máy Mac ngủ, đồng hồ thật
  /// vẫn trôi. Test nào đang chờ `Future.delayed` thật lúc đó sẽ quá hạn 30
  /// giây, rồi phần còn lại của nó chạy tiếp và đọc nhầm `cubit` của test sau.
  void fakeTimeTest(String description, Future<void> Function() body) {
    test(description, () async {
      final time = FakeAsync();
      var finished = false;
      (Object, StackTrace)? failure;
      time
          .run((_) {
            repo = FakePremiumRepository();
            users = StreamController<String?>.broadcast();
            return Future.sync(body).whenComplete(() async {
              await cubit.close();
              await users.close();
            });
          })
          .then<void>(
            (_) {
              finished = true;
            },
            onError: (Object error, StackTrace stack) {
              finished = true;
              failure = (error, stack);
            },
          );
      // `StreamSubscription.cancel()` (trong cubit.close) trả về Future có sẵn
      // của zone gốc: phần chạy sau nó đi qua hàng microtask thật. Nên xen kẽ:
      // chạy hết việc trong thời gian giả, rồi nhường 1 microtask thật.
      // Không có timer thật nào.
      for (var turn = 0; !finished && turn < 100; turn++) {
        time.flushTimers();
        await Future<void>.value();
      }
      if (failure case (final error, final stack)) {
        Error.throwWithStackTrace(error, stack);
      }
      expect(finished, isTrue, reason: 'Test còn chờ việc không bao giờ xong');
    });
  }

  group('Theo tài khoản', () {
    fakeTimeTest(
      'Tài khoản đã mua (có trên máy chủ) → không quảng cáo',
      () async {
        repo.seed('u1');
        await start();
        expect(
          cubit.state,
          const PremiumState(status: PremiumStatus.premium, price: _price),
        );
      },
    );

    fakeTimeTest('Tài khoản chưa mua → có quảng cáo, có giá để mua', () async {
      await start();
      expect(cubit.state, const PremiumState(price: _price));
      expect(cubit.state.canBuy, isTrue);
    });

    fakeTimeTest(
      'Mua xong → ghi cho đúng tài khoản trên máy chủ, báo cảm ơn',
      () async {
        await start();
        final states = <PremiumState>[];
        final sub = cubit.stream.listen(states.add);
        await cubit.buy();
        store.send(PurchaseOutcome.purchased, purchaseKey: 'ios_42');
        await _settle();
        await sub.cancel();

        expect(
          states,
          contains(
            const PremiumState(status: PremiumStatus.busy, price: _price),
          ),
        );
        expect(
          states,
          contains(
            const PremiumState(
              status: PremiumStatus.premium,
              price: _price,
              message: AppStrings.purchaseSuccess,
            ),
          ),
        );
        expect(cubit.state.isPremium, isTrue);
        expect(repo.purchases['ios_42'], 'u1');
        expect(repo.premiumUids, contains('u1'));
      },
    );

    fakeTimeTest(
      'Đổi tài khoản A (đã mua) → B (chưa mua): B có quảng cáo',
      () async {
        repo.seed('u1');
        await start();
        expect(cubit.state.isPremium, isTrue);

        users.add('u2');
        await _settle();
        expect(cubit.state, const PremiumState(price: _price));
      },
    );

    fakeTimeTest('Đăng xuất → có quảng cáo', () async {
      repo.seed('u1');
      await start();
      users.add(null);
      await _settle();
      expect(cubit.state.isPremium, isFalse);
    });

    fakeTimeTest(
      'B khôi phục giao dịch của A (chung Apple ID) → báo, B vẫn có quảng cáo',
      () async {
        repo.seed('u1', purchaseKey: 'ios_1');
        await start(
          withStore: FakePremiumStore(
            restoreOutcome: PurchaseOutcome.purchased,
            restoreKey: 'ios_1',
          ),
          user: 'u2',
        );
        await cubit.restore();
        await _settle();

        expect(
          cubit.state,
          const PremiumState(
            price: _price,
            message: AppStrings.purchaseOwnedByOther,
          ),
        );
        expect(repo.premiumUids, isNot(contains('u2')));
        expect(repo.purchases['ios_1'], 'u1');
      },
    );

    fakeTimeTest(
      'Khôi phục giao dịch của chính mình (máy mới) → không quảng cáo',
      () async {
        repo.purchases['ios_1'] = 'u1'; // có giao dịch nhưng thiếu premium/u1
        await start(
          withStore: FakePremiumStore(
            restoreOutcome: PurchaseOutcome.purchased,
          ),
        );
        await cubit.restore();
        await _settle();
        expect(cubit.state.isPremium, isTrue);
      },
    );

    fakeTimeTest(
      'Không ghi được lên máy chủ (mất mạng) → báo, không bật gỡ quảng cáo',
      () async {
        await start();
        repo.failNextClaim = true;
        await cubit.buy();
        store.send(PurchaseOutcome.purchased);
        await _settle();

        expect(
          cubit.state,
          const PremiumState(
            price: _price,
            message: AppStrings.purchaseSaveFailed,
          ),
        );
        expect(repo.premiumUids, isEmpty);
      },
    );

    fakeTimeTest('Giao dịch gửi lại lúc mở app, trước khi biết tài khoản → ghi khi đăng nhập', () async {
      await start(user: null);
      store.send(PurchaseOutcome.purchased, purchaseKey: 'ios_7');
      await _settle();
      expect(cubit.state.isPremium, isFalse);

      users.add('u1');
      await _settle();
      expect(cubit.state.isPremium, isTrue);
      expect(repo.purchases['ios_7'], 'u1');
    });

    fakeTimeTest(
      'Giao dịch đến sau khi đăng xuất bị bỏ, tài khoản sau không nhận nhầm',
      () async {
        await start();
        users.add(null);
        await _settle();
        store.send(PurchaseOutcome.purchased, purchaseKey: 'ios_9');
        await _settle();

        users.add('u2');
        await _settle();
        expect(cubit.state.isPremium, isFalse);
        expect(repo.premiumUids, isNot(contains('u2')));
        expect(repo.purchases, isNot(contains('ios_9')));
      },
    );

    fakeTimeTest('Cửa hàng báo mua xong nhưng không có mã giao dịch → không ghi, báo khôi phục', () async {
      await start();
      await cubit.buy();
      store.sendWithoutKey(PurchaseOutcome.purchased);
      await _settle();
      expect(
        cubit.state,
        const PremiumState(
          price: _price,
          message: AppStrings.purchaseSaveFailed,
        ),
      );
      expect(repo.purchases, isEmpty);
    });

    fakeTimeTest(
      'Chưa đăng nhập bấm mua → nhắc đăng nhập, không mở thanh toán',
      () async {
        await start(user: null);
        await cubit.buy();
        expect(cubit.state.message, AppStrings.loginToBuy);
        expect(store.buyCalls, 0);
      },
    );
  });

  group('Báo cửa hàng "đã giao hàng" chỉ sau khi lưu xong', () {
    fakeTimeTest('Thư viện cửa hàng lỗi khi báo "đã giao hàng" → vẫn hiện kết quả, nút không kẹt', () async {
      repo.seed('u1', purchaseKey: 'ios_0');
      await start(user: 'u2');
      store.completeThrows = true;
      await cubit.buy();
      store.send(PurchaseOutcome.purchased, purchaseKey: 'ios_0');
      await _settle();
      expect(
        cubit.state,
        const PremiumState(
          price: _price,
          message: AppStrings.purchaseOwnedByOther,
        ),
      );
    });

    fakeTimeTest('Lưu thành công → báo cửa hàng', () async {
      await start();
      store.send(PurchaseOutcome.purchased, purchaseKey: 'ios_5');
      await _settle();
      expect(store.completed, ['ios_5']);
    });

    fakeTimeTest(
      'Giao dịch thuộc tài khoản khác → vẫn báo cửa hàng (đã xử lý xong)',
      () async {
        repo.seed('u1', purchaseKey: 'ios_5');
        await start(user: 'u2');
        store.send(PurchaseOutcome.purchased, purchaseKey: 'ios_5');
        await _settle();
        expect(store.completed, ['ios_5']);
      },
    );

    fakeTimeTest(
      'Lưu thất bại → KHÔNG báo, để cửa hàng gửi lại lần mở app sau',
      () async {
        await start();
        repo.failNextClaim = true;
        store.send(PurchaseOutcome.purchased, purchaseKey: 'ios_5');
        await _settle();
        expect(store.completed, isEmpty);
      },
    );

    fakeTimeTest(
      'Giao dịch chờ lúc mở app → báo sau khi đăng nhập và lưu xong',
      () async {
        await start(user: null);
        store.send(PurchaseOutcome.purchased, purchaseKey: 'ios_5');
        await _settle();
        expect(store.completed, isEmpty);

        users.add('u1');
        await _settle();
        expect(store.completed, ['ios_5']);
      },
    );

    fakeTimeTest('Không có mã giao dịch → KHÔNG báo', () async {
      await start();
      store.sendWithoutKey(PurchaseOutcome.purchased);
      await _settle();
      expect(store.completed, isEmpty);
    });

    fakeTimeTest(
      'Lỗi lạ khi lưu (không phải lỗi Firebase) → báo lỗi, nút không kẹt',
      () async {
        await start();
        repo.throwNextClaim = StateError('channel broke');
        await cubit.buy();
        store.send(PurchaseOutcome.purchased);
        await _settle();
        expect(
          cubit.state,
          const PremiumState(
            price: _price,
            message: AppStrings.purchaseSaveFailed,
          ),
        );
        expect(store.completed, isEmpty);
      },
    );
  });

  group('Cửa hàng', () {
    fakeTimeTest(
      'Chưa có sản phẩm: bấm mua thì hỏi lại, vẫn không có thì báo',
      () async {
        await start(withStore: FakePremiumStore(product: null));
        await cubit.buy();
        expect(
          cubit.state,
          const PremiumState(message: AppStrings.storeUnavailable),
        );
        expect(store.buyCalls, 0);
      },
    );

    fakeTimeTest(
      'Mở app chưa lấy được giá: bấm mua thì lấy lại giá rồi mở thanh toán',
      () async {
        await start(withStore: FakePremiumStore(failedLoads: 1));
        expect(cubit.state.price, isNull);
        await cubit.buy();
        expect(
          cubit.state,
          const PremiumState(status: PremiumStatus.busy, price: _price),
        );
        expect(store.buyCalls, 1);
      },
    );

    fakeTimeTest('Hủy thanh toán → quay lại, không báo lỗi', () async {
      await start();
      await cubit.buy();
      store.send(PurchaseOutcome.canceled);
      await _settle();
      expect(cubit.state, const PremiumState(price: _price));
    });

    fakeTimeTest('Thanh toán lỗi → báo lỗi', () async {
      await start();
      await cubit.buy();
      store.send(PurchaseOutcome.failed);
      await _settle();
      expect(
        cubit.state,
        const PremiumState(price: _price, message: AppStrings.purchaseFailed),
      );
    });

    fakeTimeTest('Không mở được bảng thanh toán → báo lỗi', () async {
      await start(withStore: FakePremiumStore(buyStarts: false));
      await cubit.buy();
      expect(
        cubit.state,
        const PremiumState(price: _price, message: AppStrings.purchaseFailed),
      );
    });

    fakeTimeTest('Giao dịch chờ duyệt → báo đang chờ', () async {
      await start();
      await cubit.buy();
      store.send(PurchaseOutcome.pending);
      await _settle();
      expect(
        cubit.state,
        const PremiumState(price: _price, message: AppStrings.purchasePending),
      );
    });

    fakeTimeTest(
      'Khôi phục: không có giao dịch cũ → báo đã kiểm tra',
      () async {
        await start();
        await cubit.restore();
        await _settle();
        expect(
          cubit.state,
          const PremiumState(price: _price, message: AppStrings.restoreChecked),
        );
      },
    );

    fakeTimeTest('Đã gỡ quảng cáo thì bấm mua không làm gì', () async {
      repo.seed('u1');
      await start();
      await cubit.buy();
      expect(store.buyCalls, 0);
    });
  });
}
