use RikkeiClinicDB;

-- input:
-- p_patient_id : mã bệnh nhân
-- p_phone : số điện thoại

-- output:
-- p_total_due : tổng nợ
-- p_message : thông báo trạng thái


-- cách 1:
-- dùng if else để kiểm tra từng trường hợp id hoặc phone

-- ưu điểm:
-- dễ đọc
-- dễ debug

-- nhược điểm:
-- code dài nếu nhiều điều kiện


-- cách 2:
-- dùng where linh hoạt với or

-- ví dụ:
-- where patient_id = p_patient_id
-- or phone = p_phone

-- ưu điểm:
-- code ngắn hơn

-- nhược điểm:
-- khó kiểm soát logic hơn
-- dễ lấy sai dữ liệu nếu viết điều kiện không chặt


-- chọn cách 1 vì dễ hiểu và phù hợp cho bài toán nhỏ


-- luồng xử lý:
-- kiểm tra cả id và phone có null không
-- nếu null hết thì báo lỗi
-- nếu có dữ liệu thì tìm bệnh nhân
-- nếu không tìm thấy thì trả về 0
-- nếu tìm thấy thì lấy total_due trả về


drop procedure if exists GetPatientDebt;

delimiter //

create procedure GetPatientDebt(
    in p_patient_id int,
    in p_phone varchar(15),
    out p_total_due decimal(18,2),
    out p_message varchar(100)
)
begin

    if p_patient_id is null and p_phone is null then

        set p_total_due = 0;
        set p_message = 'Loi: khong duoc de trong';

    elseif exists (
        select *
        from Patients
        where patient_id = p_patient_id
        or phone = p_phone
    ) then

        select pi.total_due
        into p_total_due
        from Patient_Invoices pi
        join Patients p
        on pi.patient_id = p.patient_id
        where p.patient_id = p_patient_id
        or p.phone = p_phone
        limit 1;

        set p_message = 'Tim thay benh nhan';

    else

        set p_total_due = 0;
        set p_message = 'Khong tim thay benh nhan';

    end if;

end //

delimiter ;

call GetPatientDebt(1,null,@debt,@msg);
select @debt,@msg;

call GetPatientDebt(null,'0912222333',@debt,@msg);
select @debt,@msg;

call GetPatientDebt(null,null,@debt,@msg);
select @debt,@msg;

call GetPatientDebt(999,null,@debt,@msg);
select @debt,@msg;