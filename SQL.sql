-- school_1 إنشاء قاعدة بيانات باسم 
CREATE DATABASE school_1;
CREATE DATABASE school_2;  -- ممكن تنشئ اكثر من قاعدة بيانات

/* تشبيه مبسط جدًا:
السيرفر = مدينة.
قاعدة البيانات = مبنى.
طابق داخل المبنى = schema
الجداول = الغرف داخل الطابق.
😄 ولا يمكن يكون طابق داخل طابق  */

-- school_1 الانتقال لاستخدام قاعدة البيانات 
USE school_1;

-- انشاء-------------------------------

CREATE SCHEMA people;  -- ملف داخل قاعدة البيانات الحالية

-- schema people داخل man معناها جدول اسمه  people.man
CREATE TABLE people.man (
  id INT PRIMARY KEY,
  name VARCHAR(100),
  age INT
);

-- إنشاء جدول جديد اسمه students
-- يربط بين جدولين  بحيث القيم في عمود معين موجودة فعلًا من الجدول الرئيسي PRIMARY KEY 
-- تزداد تلقائيًا عند إدخال صف جديد id يجعل قيمة AUTO_INCREMENT.
CREATE TABLE students (
    id INT PRIMARY KEY AUTO_INCREMENT,
    -- هذا الحقل مطلوب ولا يمكن أن يبقى فارغًا NOT NULL
    -- عمود نصي بحد أقصى 100 حرف name VARCHAR(100) 
    name VARCHAR(100) NOT NULL,  
    email VARCHAR(100) UNIQUE,  -- القيم غير مكررة UNIQUE
    -- يفرض شرط  على البيانات أثناء الإدخال
    age INT CHECK (age >= 5 AND age <= 100),
    -- برقم عشري بـ5 ارقام و 2 بعد الفاصل مثل100.00 DECIMAL(5,2)
    -- القيمة الافتراضية 0 DEFAULT 0
    grade DECIMAL(5,2) DEFAULT 0,
    -- لو ما أدخلنا أي قيمة لهذا العمود عند الإضافة، يقوم النظام تلقائيًا بوضع تاريخ اليوم الحالي DEFAULT CURRENT_DATE
    -- يخزن اليوم والشهر والسنة فقط بدون الوقت =DATE نوع البيانات
    join_date DATE DEFAULT CURRENT_DATE
);


-- ادخال-------------------------------

-- NOT NULL إن لم يكن DEFAULT أو NULL إذا لم تذكر عمودًا فإنه يحصل على
INSERT INTO students (name, age, grade)
VALUES ('Ahmad', 20, 88.5);   -- إدخال صف واحد

-- إدخال عدة صفوف دفعة واحدة
INSERT INTO students (name, age, grade)
VALUES 
  ('Sara', 19, 92.0),
  ('Omar', 21, 75.25);


-- استدعاء-------------------------------

-- مختلفة Schemas تعامل مع جداول مختلفة في
-- قبل اسم الجدول schemaتكتب اسم الـ
SELECT * FROM people.man; 

-- جلب كل الأعمدة من كل الصفوف
SELECT * FROM students;

-- اعطني جميع الأسماء من جدول الطلاب لكن بدون تكرار، أي كل اسم مرة واحدة فقط
SELECT DISTINCT name FROM students;

-- AS طريقتين للاسم لمستعار ممكن مع او بدون 
SELECT student_name AS name, grade mark
FROM students;

-- عدد الصفوف في كل مجموعة COUNT(*)
SELECT age, COUNT(*) AS num_students,
AVG(grade) AS avg_grade -- المتوسط
FROM students
GROUP BY age  -- age حسب المتشابه في (grade)للـ AVG يجيب 
-- بعد دوال تجميعية WHERE لكن يطبق بعد التجميع  لا يمكنك استخدام WHERE يشبه HAVING
HAVING AVG(grade) >= 75;

SELECT * FROM students 
where age between 20 and 30; -- لازم الرقم الاول اصغر

SELECT * FROM students 
where age > 20 and age < 30;

SELECT * FROM students 
where age = 20 or age > 30;

SELECT * FROM students 
where age in (12,20,35,40,55); -- يجيب الي موجود من القائمة

SELECT * FROM students 
where name like 'w%';    -- W جيب الي يبدا ب

SELECT * FROM students 
where name like 'w%';    -- W جيب الي ما يبدا ب

SELECT * FROM students 
where name like 'w__';  -- مع حرفين قدامه W جيب الي يبدا ب

SELECT * FROM students 
where age is null;      -- null الي فيها 

SELECT * FROM students 
where age is not null;  -- null الي ما فيها 

-- جلب أعمدة محددة مع شرط وترتيب
SELECT id, name, grade FROM students  -- اختر أعمدة محددة من الجدول
WHERE age > 18 AND grade >= 80
-- للترتيب التصاعدي ASC\ تنازليًا grade رتب النتائج حسب العمود DESC 
ORDER BY grade DESC   
LIMIT 10; -- عرض أول 10 نتائج

-- join-------------------------------

CREATE TABLE courses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100)
);

CREATE TABLE enrollments (
    student_id INT,
    course_id INT,
    enrolled_on DATE,
    -- بعض الناس يفضلون تعريف كل الأعمدة أولاً، ثم يضيفون المفاتيح والقيود في النهاية للتنظيم فقطPRIMARY KEY ممكن تستخدم احد طريقتين في تحديد
    -- بحيث لا يتكرر طالب في نفس المادة student_id و course_id المفتاح الأساسي مركب من
    PRIMARY KEY (student_id, course_id), -- PRIMARY KEYنحدد الاعمدة للـ
    -- students الي في جدول id مع student_id يربط
    FOREIGN KEY (student_id) REFERENCES students(id),

    -- NULL يغير القيم المرتبطة إلى ON DELETE SET NULL
    -- نفس اذا ما كتبت شي يمنع الحذف ON DELETE RESTRICT و ON DELETE NO ACTION
    -- يحذف كل الصفوف المرتبطة تلقائيًا ON DELETE CASCADE
    -- coursesيحذف تلقائيا معلوماتة من الجداول الثانية المرتبطة بـ courses تعني إذا تم حذف الطالب من جدول
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE
);

-- النقطة معناها خذ هذا العمود مني
-- الاسماء المستعارة للجدول؛ الجدول نحددة تحت s,e,c
-- SELECT اللي يحدد الأعمدة اللي تنعرض في النتيجة هو سطر
SELECT s.id, s.name, c.title, e.enrolled_on
FROM students s -- الجدول الي بيعرض اعمدته زائد الاعمدة من الشروط الي تحت
-- مع students هنا المقصد يعض اعمدة 
-- يحدد قانون التطابق ON
JOIN courses c ON e.course_id = c.id  -- 
JOIN enrollments e ON s.id = e.student_id       -- تطابق
JOIN enrollments e ON s.id = e.student_id AND e.year = 2025  -- شرط مركب
JOIN enrollments e ON s.salary > e.min_salary;  -- شرط غير تساوي
-- القيم المتشابهة INNER JOIN أو JOIN
-- قيم جدول اليسار عدا المتشابه LEFT JOIN
-- قيم جدول اليمين عدا المتشابه RIGHT JOIN
-- جميع القيم في الجدولين FULL OUTER JOIN


-- UPDATE-------------------------------
UPDATE students        -- تحدد جدول التحديث
SET grade = grade + 5  -- قيمة جديدة للعمود
WHERE id = 1;          -- العنصر المراد بدونها يتم تحديث كل الصفوف


-- DELETE-----
DELETE FROM students WHERE id = 2; -- يحذف صفوفا طبقا لشرط
TRUNCATE TABLE students;           -- يفرغ الجدول بالكامل


-- تغيير خواص-----
-- لإضافة أو حذف أعمدة أو تغيير خواصها ALTER TABLE
ALTER TABLE students ADD COLUMN email VARCHAR(255);
ALTER TABLE students DROP COLUMN age;


-- الاستعلام المحفوظ-----
-- عبارة عن استعلام محفوظ يمكن استخدامه كما لو كان جدولً مفيد لتبسيط لإعادة الاستخدام VIEW
CREATE VIEW top_students AS
SELECT id, name, grade FROM students WHERE grade >= 90;


-- المعاملات--------------------------------------
-- Transaction = مجموعة أوامر تُنفَّذ كعملية واحدة
-- نستخدم المعاملات عند تغييرات متعددة مترابطة
START TRANSACTION; -- ابدأ المعاملة
-- يقفل الصف للمعاملة الحالية يجعل قراءة الرصيد آمنة من تغييرات معاملات أخرى FOR UPDATE
SELECT balance FROM accounts WHERE id = 1 FOR UPDATE;
SAVEPOINT sp1; -- تحفظ نقطة يمكنك الرجوع لها
UPDATE accounts SET balance = balance - 100 WHERE id = 1; -- اخصم من الحساب المرسل
ROLLBACK TO SAVEPOINT sp1; -- sp1 صار خطأ في خطوة 2، نرجع لنقطة 
-- إذا رصيد المرسل صار سالباً نلغي
-- او تحقق برمجي CHECK هنا نفترض تحقق خارجي مثال
UPDATE accounts SET balance = balance + 100 WHERE id = 2; -- أضف الرصيد للحساب المستلم
COMMIT;     -- لو كل شيء تمام يحفظ التعديلات
ROLLBACK;   -- أو إذا صار خطأ يلغي كل التعديلات


-- الفهرس--------------------------------------

-- لازم تحدّث الفهرس بعد كل تعديل ؛لا تضف فهارس كثيرة MySQL ملاحظة الفهارس تسّرع القراءة لكنها تبطئ قليلًا الكتابة لأن
-- "Ali" الفهرس يجمع الاسماء المتشابهة فيعرف بالضبط مكان الصفوف الي فيها
CREATE INDEX idx_name ON students(name);  -- students فهرس خاص بالعمود 
-- معناته فعلاً استخدم الفهرس  idx_name وإذا شفت فيه key راح يعطيك جدول فيه عمود اسمه
EXPLAIN SELECT * FROM students WHERE name = 'Ali';   -- اذا بتتأكد
EXPLAIN SELECT * FROM students WHERE name = '%Ali%'; -- العلامة % تمنع استخدام الفهرس


-- VIEW--------------------------------------
CREATE VIEW top_students AS       -- Python مثل الفنكشن في 
SELECT id, name, grade FROM students WHERE grade >= 90;
SELECT name FROM top_students;     -- FROM grade >= 90
SELECT COUNT(*) FROM top_students;  

-- ابحث





