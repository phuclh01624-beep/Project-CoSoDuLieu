\# TIME CARD DATABASE – CASE STUDY 3: NEW PROJECT LTD



\## 1. Giới thiệu



Đây là đồ án môn học \*\*Phân tích – Thiết kế Cơ sở dữ liệu\*\*, thực hiện tại Trường Đại học Hoa Sen.



Đề tài xây dựng cơ sở dữ liệu \*\*TimeCard\*\* cho công ty New Project Ltd, hỗ trợ quản lý khách hàng, nhân viên, dự án, thời gian làm việc, chi phí phát sinh và thanh toán.



\## 2. Công nghệ sử dụng



\- Database Management System: Microsoft SQL Server

\- Query Language: T-SQL

\- Database Tool: SQL Server Management Studio (SSMS)



\## 3. Cấu trúc dự án



```text

Project-CoSoDuLieu/

├── SQL\_TimeCard\_Nhom9.sql

│   └── Script tạo và thao tác với cơ sở dữ liệu

│

├── Project\_TimeCard.docx

│   └── Báo cáo đồ án

│

├── .gitattributes

├── .gitignore

└── README.md

```



\## 4. Cấu trúc cơ sở dữ liệu



Cơ sở dữ liệu TimeCard gồm 10 bảng:



\- CLIENTS

\- EMPLOYEES

\- PROJECTS

\- TIMECARDS

\- TIMECARDHOURS

\- WORKCODES

\- TIMECARDEXPENSES

\- EXPENSECODES

\- PAYMENTS

\- PAYMENTMETHODS



\## 5. Nội dung thực hiện



\- Phân tích yêu cầu và thiết kế cơ sở dữ liệu.

\- Xây dựng các bảng và mối quan hệ.

\- Thiết lập Primary Key và Foreign Key.

\- Thêm dữ liệu mẫu.

\- Viết truy vấn SQL và truy vấn tổng hợp.

\- Xây dựng Trigger, Stored Procedure và Function.

\- Thực hiện mã hóa dữ liệu.

\- Tạo tài khoản, phân quyền và quản lý truy cập.

\- Thực hiện sao lưu cơ sở dữ liệu.



\## 6. Hướng dẫn sử dụng



\*\*Bước 1:\*\* Cài đặt Microsoft SQL Server và SQL Server Management Studio (SSMS).



\*\*Bước 2:\*\* Mở file `SQL\_TimeCard\_Nhom9.sql` bằng SSMS.



\*\*Bước 3:\*\* Kiểm tra các đường dẫn lưu trữ dữ liệu trong script và điều chỉnh nếu cần.



\*\*Bước 4:\*\* Chọn Execute để chạy script.



\*\*Bước 5:\*\* Kiểm tra cơ sở dữ liệu TimeCard trong SQL Server Object Explorer.



\*\*Lưu ý:\*\* Kiểm tra các câu lệnh xóa hoặc tạo lại cơ sở dữ liệu trước khi chạy script để tránh mất dữ liệu hiện có.



\## 7. Thành viên thực hiện



| MSSV | Họ và tên |

|---|---|

| 22302267 | Trầm Bảo Nhi |

| 22301624 | Lại Hoàng Phúc |

| 22301640 | Võ Trần Tiến Phát |



\*\*Giảng viên hướng dẫn:\*\* Đặng Thanh Linh Phú



\*\*Trường:\*\* Đại học Hoa Sen – Khoa Công nghệ Thông tin



\*\*Thời gian thực hiện:\*\* 07/2025

