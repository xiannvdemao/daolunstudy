-- ================================================
-- 学生成绩管理系统 - 数据库建表脚本
-- MySQL 8.0+
-- ================================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS student_score_db
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE student_score_db;

-- ================================================
-- 1. 学生表（Student）
-- ================================================
CREATE TABLE student (
    student_id   VARCHAR(20)    NOT NULL COMMENT '学号',
    name         VARCHAR(50)    NOT NULL COMMENT '姓名',
    gender       CHAR(2)        NOT NULL COMMENT '性别（男/女）',
    birth_date   DATE                    COMMENT '出生日期',
    class_name   VARCHAR(50)    NOT NULL COMMENT '班级',
    major        VARCHAR(100)   NOT NULL COMMENT '专业',
    phone        VARCHAR(20)             COMMENT '联系电话',
    created_at   TIMESTAMP      DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at   TIMESTAMP      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (student_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生表';

-- ================================================
-- 2. 课程表（Course）
-- ================================================
CREATE TABLE course (
    course_id     VARCHAR(20)    NOT NULL COMMENT '课程号',
    course_name   VARCHAR(100)   NOT NULL COMMENT '课程名称',
    credit        INT            NOT NULL COMMENT '学分（1-6）',
    semester      VARCHAR(20)    NOT NULL COMMENT '开课学期（如：2024-1）',
    created_at    TIMESTAMP      DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at    TIMESTAMP      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (course_id),
    CONSTRAINT chk_credit CHECK (credit >= 1 AND credit <= 6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程表';

-- ================================================
-- 3. 成绩表（Score）
-- ================================================
CREATE TABLE score (
    student_id   VARCHAR(20)    NOT NULL COMMENT '学号',
    course_id    VARCHAR(20)    NOT NULL COMMENT '课程号',
    score        DECIMAL(5,2)   NOT NULL COMMENT '分数（0-100）',
    exam_date    DATE           NOT NULL COMMENT '考试日期',
    created_at   TIMESTAMP      DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (student_id, course_id),
    CONSTRAINT fk_score_student FOREIGN KEY (student_id) REFERENCES student(student_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_score_course FOREIGN KEY (course_id) REFERENCES course(course_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_score CHECK (score >= 0 AND score <= 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成绩表';

-- ================================================
-- 4. 常用索引
-- ================================================
CREATE INDEX idx_student_class ON student(class_name);
CREATE INDEX idx_student_major ON student(major);
CREATE INDEX idx_course_semester ON course(semester);
CREATE INDEX idx_score_exam_date ON score(exam_date);

-- ================================================
-- 5. 插入测试数据
-- ================================================

-- 学生数据
INSERT INTO student (student_id, name, gender, birth_date, class_name, major, phone) VALUES
('20240101', '张三', '男', '2002-05-15', '计算机2401', '计算机科学与技术', '13800138001'),
('20240102', '李四', '女', '2003-02-20', '计算机2401', '计算机科学与技术', '13800138002'),
('20240103', '王五', '男', '2002-11-08', '计算机2402', '软件工程', '13800138003'),
('20240201', '赵六', '女', '2003-07-22', '软件2401', '软件工程', '13800138004'),
('20240202', '孙七', '男', '2002-09-30', '软件2401', '软件工程', '13800138005');

-- 课程数据
INSERT INTO course (course_id, course_name, credit, semester) VALUES
('CS101', '数据库原理', 4, '2024-1'),
('CS102', '数据结构', 3, '2024-1'),
('CS103', '操作系统', 4, '2024-2'),
('CS104', '计算机网络', 3, '2024-2'),
('MA101', '高等数学', 5, '2024-1');

-- 成绩数据
INSERT INTO score (student_id, course_id, score, exam_date) VALUES
('20240101', 'CS101', 92.5, '2024-06-20'),
('20240101', 'CS102', 88.0, '2024-06-22'),
('20240101', 'MA101', 85.5, '2024-06-25'),
('20240102', 'CS101', 95.0, '2024-06-20'),
('20240102', 'CS102', 91.0, '2024-06-22'),
('20240103', 'CS101', 78.0, '2024-06-20'),
('20240103', 'CS102', 82.5, '2024-06-22'),
('20240201', 'CS101', 88.5, '2024-06-20'),
('20240201', 'CS103', 90.0, '2024-07-15'),
('20240202', 'CS101', 72.0, '2024-06-20'),
('20240202', 'CS103', 85.0, '2024-07-15');
