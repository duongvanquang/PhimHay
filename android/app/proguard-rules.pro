# Luật R8 riêng của app (Flutter tự thêm file này vào bản release).

# WorkManager 2.7.0 + Room 2.2.5 (SDK quảng cáo / Firebase kéo vào) tạo
# androidx.work.impl.WorkDatabase_Impl bằng reflection (constructor không tham số).
# R8 full mode giữ tên lớp nhưng bỏ constructor → bản release crash ngay lúc mở:
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
