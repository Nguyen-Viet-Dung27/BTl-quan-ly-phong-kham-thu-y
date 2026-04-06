# Hướng Dẫn Cài Đặt và Chạy Dự Án PetCare
(Hệ Thống Quản Lý Phòng Khám Thú Y)

Dự án này là một ứng dụng Web Java thuần (JSP/Servlet) quản lý bằng Maven.

## 1. Yêu cầu phần mềm (Prerequisites)
Để chạy được dự án, máy tính của bạn cần cài đặt sẵn:
- **Java Development Kit (JDK):** Phiên bản 17.
- **Maven:** Version 3.6 trở lên.
- **Cơ sở dữ liệu:** MySQL Server (version 8.0, 9.x).
- **Web Server:** Apache Tomcat **9.0**. *(Lưu ý: Không dùng Tomcat 10 vì Tomcat 10 dùng bộ thư viện `jakarta.*` không tương thích với `javax.*` của dự án)*.
- **IDE:** IntelliJ IDEA Ultimate hoặc Eclipse Enterprise.

## 2. Cài đặt Cơ Sở Dữ Liệu
1. Khởi động MySQL Server.
2. Tạo database cho dự án (ví dụ: `petcare_db`).
3. Import file cơ sở dữ liệu (`.sql`) để khởi tạo các bảng và dữ liệu mẫu (nếu bạn đã có file dump SQL cho dự án này).
4. Kiểm tra mã nguồn, tìm đến file chứa cấu hình kết nối Datbase (Thường là `src/main/resources/application.properties` hoặc file DatabaseUtils/DBConnect.java) để sửa lại **Username** và **Password** cho đúng với cấu hình MySQL trên máy bạn.

## 3. Cách chạy bằng IntelliJ IDEA (Khuyến nghị)
1. Mở IntelliJ IDEA -> Chọn **Open...** -> Trỏ đến thư mục dự án `BTLJAVACUOI`.
2. Chờ IDE nhận diện và tải các thư viện Maven (Dependencies).
3. Ở góc trên cùng bên phải, click vào **Current File** (hoặc **Add Configuration...**) -> Chọn **Edit Configurations...**
4. Bấm dấu `+` ở góc trên cùng bên trái -> Tìm và chọn **Tomcat Server** -> **Local**.
   - Trong tab **Server**, tại mục *Application server*, hãy chọn đường dẫn đến thư mục cài đặt Tomcat 9 của bạn.
5. Chuyển sang tab **Deployment**:
   - Bấm dấu `+` -> Chọn **Artifact...**
   - Chọn `petcare-clinic:war` hoặc `petcare-clinic:war exploded`.
   - Mục *Application context* bên dưới, bạn điền là `/` (hoặc `/petcare` tuỳ bạn).
6. Bấm **Apply** rồi **OK**.
7. Bấm nút **Run** (mũi tên màu xanh lá) để khởi chạy.
8. Trình duyệt sẽ tự động mở lên tại địa chỉ `http://localhost:8080/`

## 4. Cách build và deploy thủ công (Terminal + Tomcat)
Nếu bạn không dùng IDE để chạy trực tiếp, có thể biên dịch ra file thủ công:

1. Mở Terminal / Command Prompt tại thư mục dự án (`d:\TESTALL\BTLJAVACUOI`).
2. Biên dịch source code ra file `.war` bằng Maven:
   ```bash
   mvn clean package
   ```
3. Sau khi build thành công (`BUILD SUCCESS`), truy cập vào thư mục `target/`, bạn sẽ thấy một file tên là `petcare.war`.
4. Copy file `petcare.war` này.
5. Mở thư mục cài đặt Tomcat 9 trên máy bạn, tìm đến thư mục `webapps` và dán file `petcare.war` vào đó.
6. Quay lại thư mục `bin` của Tomcat, chạy file:
   - Hệ điều hành Windows: Click đúp vào `startup.bat`
   - Hệ điều hành Mac/Linux: Chạy lệnh `sh startup.sh`
7. Mở trình duyệt web lên và truy cập: `http://localhost:8080/petcare`

---

**Troubleshooting (Các lỗi thường gặp):**
- **Lỗi 8080 already in use:** Một phần mềm khác đang chiếm cổng 8080. Cần đổi port của Tomcat trong `conf/server.xml` hoặc tắt tiến trình đang chạy port 8080.
- **Lỗi không kết nối được DB (Access Denied / Communication Link Failure):** Hãy check lại Username, Password và Port MySQL đã đúng với cấu hình trên máy bạn chưa.
- **ClassNotFoundException:** Xảy ra do bạn chạy nhầm trên Tomcat 10. Hãy tải và sử dụng Tomcat 9.
