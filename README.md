# Hệ Thống Quản Lý Thuê Trọ (JSP / Servlet / Bootstrap / MySQL)

## 1. Cấu trúc dự án

- `database/rental_management.sql`: Script tạo cơ sở dữ liệu `rental_management`, bảng `payment_methods` (3 hình thức thanh toán: Theo tháng, Theo quý, Theo năm), bảng `rental_rooms` (khóa chính, khóa ngoại) và dữ liệu mẫu.
- `pom.xml`: Cấu hình Maven WAR (`quanlythuetro`) với Jakarta Servlet 6.0, Jakarta JSTL 3.0, MySQL Connector/J 8.3.0, JUnit 4.12 và `cargo-maven3-plugin` (Tomcat 10x).
- `src/main/resources/db.properties`: Cấu hình kết nối MySQL (`db.url`, `db.username`, `db.password`).
- `src/main/java/com/quanlythuetro/`:
  - `model/`: `PaymentMethod`, `RentalRoom`
  - `util/`: `DBConnection`, `RentalValidator`
  - `dao/`: `PaymentMethodDAO`, `RentalRoomDAO`
  - `servlet/`: `RentalListServlet` (`/rentals`), `RentalCreateServlet` (`/rentals/create`), `RentalDeleteServlet` (`/rentals/delete`)
- `src/main/webapp/WEB-INF/views/rental-list.jsp`: Màn hình danh sách, tìm kiếm tương đối, modal tạo mới (kèm validation client & server) và modal xác nhận xóa (không dùng `confirm()` của JS).
- `src/test/java/com/quanlythuetro/util/RentalValidatorTest.java`: Unit test kiểm tra toàn bộ quy tắc validate.

## 2. Hướng dẫn chạy dự án

1. **Khởi tạo cơ sở dữ liệu MySQL**:
   Chạy file `database/rental_management.sql` trong MySQL Workbench hoặc MySQL CLI:
   ```sql
   SOURCE database/rental_management.sql;
   ```
2. **Kiểm tra cấu hình kết nối MySQL**:
   Cập nhật `src/main/resources/db.properties` (mặc định `rental_management`, `root` / `123456`) hoặc đặt biến môi trường `RENTAL_DB_URL`, `RENTAL_DB_USER`, `RENTAL_DB_PASSWORD`.
3. **Build & chạy test bằng Maven**:
   ```powershell
   mvn clean package
   ```
4. **Chạy trên Tomcat 10.1**:
   - Deploy `target/quanlythuetro.war` vào Tomcat 10.1 (`%CATALINA_HOME%\webapps`), hoặc chạy `mvn cargo:run`.
   - Truy cập: `http://localhost:8080/quanlythuetro/rentals`
"# baithimodule3" 
