# 面向对象分析与设计 - 上机实验报告

## 一、实验基本信息

| 项目 | 内容 |
|------|------|
| 实验名称 | 面向对象分析与设计实践 |
| 实验日期 | 2026年4月3日 |
| 实验学时 | 2学时（80分钟） |
| 实验类型 | 设计性 |
| 案例 | 高校图书借阅系统 |

---

## 二、实验目标

- [x] 掌握面向对象分析（OOA）方法
- [x] 掌握面向对象设计（OOD）方法
- [x] 理解 SOLID 设计原则
- [x] 能够绘制类图

---

## 三、对象分析

### 3.1 需求描述

> 学生和教师可以借阅图书。每本图书有ISBN、书名、作者、出版社。借阅时需登记借阅人、借阅日期、应还日期。图书管理员负责管理图书和借阅记录。系统需要记录借阅历史，并支持逾期罚款计算。

### 3.2 名词提取

从需求中提取所有名词：

| 类别 | 名词 |
|------|------|
| 角色 | 学生、教师、图书管理员 |
| 实体 | 图书、ISBN、书名、作者、出版社 |
| 业务 | 借阅人、借阅日期、应还日期、借阅记录、借阅历史、逾期罚款 |

### 3.3 核心对象筛选

| 对象 | 类型 | 说明 |
|------|------|------|
| User（用户） | 抽象类/Trait | 学生和教师的抽象，定义通用接口 |
| Student（学生） | 实体 | 继承 User，借阅上限5本 |
| Teacher（教师） | 实体 | 继承 User，借阅上限10本 |
| Book（图书） | 实体 | 核心业务对象，包含图书基本信息 |
| BorrowRecord（借阅记录） | 实体 | 记录借阅信息，包含借阅日期、应还日期、归还日期 |
| FineCalculator（罚款计算器） | 接口/Trait | 计算逾期罚款的抽象接口 |
| Librarian（图书管理员） | 角色 | 系统用户，负责管理图书和借阅记录 |

### 3.4 对象关系分析

```
User（抽象）
  ├── Student（实现）
  └── Teacher（实现）

User ──借阅──→ BorrowRecord ←──被借阅── Book

FineCalculator ──计算──→ BorrowRecord

Librarian ──管理──→ Book
Librarian ──管理──→ BorrowRecord
```

---

## 四、类图设计

### 4.1 完整类图（Mermaid）

```mermaid
classDiagram
    %% 用户相关类
    class User {
        <<trait>>
        +id(): &str
        +name(): &str
        +borrow_limit(): u32
        +can_borrow(): bool
    }
    
    class Student {
        -student_id: String
        -name: String
        -borrowed_count: u32
        +new(id: String, name: String): Student
    }
    
    class Teacher {
        -teacher_id: String
        -name: String
        -borrowed_count: u32
        +new(id: String, name: String): Teacher
    }
    
    %% 图书相关类
    class Book {
        -isbn: String
        -title: String
        -author: String
        -publisher: String
        -available: bool
        +new(isbn: String, title: String, author: String, publisher: String): Book
        +borrow(): Result~()~
        +return_book(): Result~()~
        +is_available(): bool
        +get_isbn(): &str
        +get_title(): &str
    }
    
    %% 借阅记录类
    class BorrowRecord {
        -id: String
        -user_id: String
        -book_isbn: String
        -borrow_date: Date
        -due_date: Date
        -return_date: Option~Date~
        -fine_amount: f64
        +new(id: String, user_id: String, book_isbn: String, borrow_date: Date, due_date: Date): BorrowRecord
        +return_book(return_date: Date): void
        +is_overdue(current_date: Date): bool
        +calculate_fine(calculator: &dyn FineCalculator, current_date: Date): f64
        +get_user_id(): &str
        +get_book_isbn(): &str
    }
    
    %% 罚款计算器接口
    class FineCalculator {
        <<trait>>
        +calculate(days_overdue: u32): f64
    }
    
    class StandardFineCalculator {
        -daily_rate: f64
        +new(daily_rate: f64): StandardFineCalculator
        +calculate(days_overdue: u32): f64
    }
    
    %% 图书管理员类
    class Librarian {
        -id: String
        -name: String
        +new(id: String, name: String): Librarian
        +add_book(book: Book): void
        +remove_book(isbn: &str): void
        +approve_borrow(record: &BorrowRecord): bool
    }
    
    %% 借阅服务类
    class BorrowService {
        -records: Vec~BorrowRecord~
        +borrow_book(user: &dyn User, book: &mut Book): Result~BorrowRecord~
        +return_book(record: &mut BorrowRecord, book: &mut Book): Result~()~
        +get_user_records(user_id: &str): Vec~&BorrowRecord~
    }
    
    %% 关系定义
    User <|.. Student : 实现
    User <|.. Teacher : 实现
    FineCalculator <|.. StandardFineCalculator : 实现
    
    User "1" --> "*" BorrowRecord : 借阅
    Book "1" --> "*" BorrowRecord : 被借阅
    BorrowRecord ..> FineCalculator : 依赖
    Librarian --> Book : 管理
    Librarian --> BorrowRecord : 管理
    BorrowService --> User : 使用
    BorrowService --> Book : 使用
    BorrowService --> BorrowRecord : 管理
```

### 4.2 类关系说明

| 关系类型 | 涉及的类 | 说明 |
|----------|----------|------|
| 实现（Realization） | User ← Student/Teacher | Student 和 Teacher 实现 User trait |
| 实现（Realization） | FineCalculator ← StandardFineCalculator | 具体计算器实现接口 |
| 关联（Association） | User → BorrowRecord | 一个用户可以有多条借阅记录 |
| 关联（Association） | Book → BorrowRecord | 一本书可以被多次借阅 |
| 依赖（Dependency） | BorrowRecord → FineCalculator | 借阅记录依赖罚款计算器 |
| 关联（Association） | Librarian → Book/BorrowRecord | 管理员管理图书和记录 |

---

## 五、核心代码实现

### 5.1 项目结构

```
src/
├── models/
│   ├── mod.rs
│   ├── user.rs
│   ├── book.rs
│   ├── borrow_record.rs
│   └── fine_calculator.rs
├── services/
│   ├── mod.rs
│   └── borrow_service.rs
└── main.rs
```

### 5.2 用户模块（models/user.rs）

```rust
// 用户抽象接口（Trait）
pub trait User {
    fn id(&self) -> &str;
    fn name(&self) -> &str;
    fn borrow_limit(&self) -> u32;
    fn can_borrow(&self) -> bool;
}

// 学生类
pub struct Student {
    pub student_id: String,
    pub name: String,
    pub borrowed_count: u32,
}

impl Student {
    pub fn new(student_id: String, name: String) -> Self {
        Self {
            student_id,
            name,
            borrowed_count: 0,
        }
    }
}

impl User for Student {
    fn id(&self) -> &str {
        &self.student_id
    }

    fn name(&self) -> &str {
        &self.name
    }

    fn borrow_limit(&self) -> u32 {
        5  // 学生最多借5本
    }

    fn can_borrow(&self) -> bool {
        self.borrowed_count < self.borrow_limit()
    }
}

// 教师类
pub struct Teacher {
    pub teacher_id: String,
    pub name: String,
    pub borrowed_count: u32,
}

impl Teacher {
    pub fn new(teacher_id: String, name: String) -> Self {
        Self {
            teacher_id,
            name,
            borrowed_count: 0,
        }
    }
}

impl User for Teacher {
    fn id(&self) -> &str {
        &self.teacher_id
    }

    fn name(&self) -> &str {
        &self.name
    }

    fn borrow_limit(&self) -> u32 {
        10  // 教师最多借10本
    }

    fn can_borrow(&self) -> bool {
        self.borrowed_count < self.borrow_limit()
    }
}
```

### 5.3 图书模块（models/book.rs）

```rust
#[derive(Debug, Clone)]
pub struct Book {
    isbn: String,
    title: String,
    author: String,
    publisher: String,
    available: bool,
}

impl Book {
    pub fn new(isbn: String, title: String, author: String, publisher: String) -> Self {
        Self {
            isbn,
            title,
            author,
            publisher,
            available: true,
        }
    }

    // 借阅图书
    pub fn borrow(&mut self) -> Result<(), String> {
        if self.available {
            self.available = false;
            Ok(())
        } else {
            Err(format!("图书 '{}' 已被借出", self.title))
        }
    }

    // 归还图书
    pub fn return_book(&mut self) -> Result<(), String> {
        if !self.available {
            self.available = true;
            Ok(())
        } else {
            Err(format!("图书 '{}' 已经在库", self.title))
        }
    }

    pub fn is_available(&self) -> bool {
        self.available
    }

    pub fn get_isbn(&self) -> &str {
        &self.isbn
    }

    pub fn get_title(&self) -> &str {
        &self.title
    }
}
```

### 5.4 罚款计算器模块（models/fine_calculator.rs）

```rust
// 罚款计算器接口
pub trait FineCalculator {
    fn calculate(&self, days_overdue: u32) -> f64;
}

// 标准罚款计算器
pub struct StandardFineCalculator {
    daily_rate: f64,  // 每日罚款金额
}

impl StandardFineCalculator {
    pub fn new(daily_rate: f64) -> Self {
        Self { daily_rate }
    }
}

impl FineCalculator for StandardFineCalculator {
    fn calculate(&self, days_overdue: u32) -> f64 {
        days_overdue as f64 * self.daily_rate
    }
}
```

### 5.5 借阅记录模块（models/borrow_record.rs）

```rust
use chrono::{Date, Local};
use crate::models::fine_calculator::FineCalculator;

pub struct BorrowRecord {
    id: String,
    user_id: String,
    book_isbn: String,
    borrow_date: Date<Local>,
    due_date: Date<Local>,
    return_date: Option<Date<Local>>,
    fine_amount: f64,
}

impl BorrowRecord {
    pub fn new(
        id: String,
        user_id: String,
        book_isbn: String,
        borrow_date: Date<Local>,
        due_date: Date<Local>,
    ) -> Self {
        Self {
            id,
            user_id,
            book_isbn,
            borrow_date,
            due_date,
            return_date: None,
            fine_amount: 0.0,
        }
    }

    // 归还图书
    pub fn return_book(&mut self, return_date: Date<Local>) {
        self.return_date = Some(return_date);
    }

    // 检查是否逾期
    pub fn is_overdue(&self, current_date: Date<Local>) -> bool {
        if let Some(return_date) = self.return_date {
            return_date > self.due_date
        } else {
            current_date > self.due_date
        }
    }

    // 计算逾期天数
    pub fn days_overdue(&self, current_date: Date<Local>) -> u32 {
        if !self.is_overdue(current_date) {
            return 0;
        }
        
        let overdue_date = if let Some(return_date) = self.return_date {
            return_date
        } else {
            current_date
        };
        
        let duration = overdue_date.signed_duration_since(self.due_date);
        duration.num_days().max(0) as u32
    }

    // 计算罚款
    pub fn calculate_fine(
        &mut self,
        calculator: &dyn FineCalculator,
        current_date: Date<Local>,
    ) -> f64 {
        let days = self.days_overdue(current_date);
        self.fine_amount = calculator.calculate(days);
        self.fine_amount
    }

    pub fn get_user_id(&self) -> &str {
        &self.user_id
    }

    pub fn get_book_isbn(&self) -> &str {
        &self.book_isbn
    }

    pub fn get_fine_amount(&self) -> f64 {
        self.fine_amount
    }
}
```

### 5.6 模块导出（models/mod.rs）

```rust
pub mod user;
pub mod book;
pub mod borrow_record;
pub mod fine_calculator;

pub use user::{User, Student, Teacher};
pub use book::Book;
pub use borrow_record::BorrowRecord;
pub use fine_calculator::{FineCalculator, StandardFineCalculator};
```

---

## 六、SOLID 原则应用

### 6.1 单一职责原则（SRP）

```rust
// ✅ 正确：每个类只负责一个职责
struct User { ... }                    // 负责用户信息
struct Book { ... }                    // 负责图书信息
struct BorrowRecord { ... }            // 负责借阅记录
struct FineCalculator { ... }          // 负责罚款计算

// ❌ 错误：一个类负责多个职责
struct User {
    fn save_to_database(&self) { ... }  // 不应该负责持久化
    fn send_email(&self) { ... }        // 不应该负责发送邮件
}
```

### 6.2 开闭原则（OCP）

```rust
// 通过 trait 实现扩展，而不是修改现有代码
pub trait FineCalculator {
    fn calculate(&self, days_overdue: u32) -> f64;
}

// 可以轻松添加新的计算器，而不修改现有代码
pub struct StandardFineCalculator { ... }
pub struct VipFineCalculator { ... }      // 新增VIP折扣
pub struct HolidayFineCalculator { ... }  // 新增节假日减免
```

### 6.3 里氏替换原则（LSP）

```rust
// Student 和 Teacher 都可以替换 User
fn process_borrow(user: &dyn User) {
    // 无论传入 Student 还是 Teacher 都能正常工作
    println!("用户 {} 可以借阅 {} 本书", user.name(), user.borrow_limit());
}
```

### 6.4 接口隔离原则（ISP）

```rust
// User trait 只包含用户相关的方法
trait User {
    fn id(&self) -> &str;
    fn name(&self) -> &str;
    fn borrow_limit(&self) -> u32;
}

// FineCalculator trait 只包含罚款计算相关的方法
trait FineCalculator {
    fn calculate(&self, days_overdue: u32) -> f64;
}
```

### 6.5 依赖倒置原则（DIP）

```rust
// 依赖抽象接口，而不是具体实现
pub struct BorrowService {
    // 不依赖具体的计算器实现
}

impl BorrowService {
    pub fn calculate_fine(
        &self,
        record: &mut BorrowRecord,
        calculator: &dyn FineCalculator,  // 依赖抽象接口
        current_date: Date<Local>,
    ) -> f64 {
        record.calculate_fine(calculator, current_date)
    }
}
```

---

## 七、测试用例

```rust
#[cfg(test)]
mod tests {
    use super::*;
    use chrono::Local;

    #[test]
    fn test_student_borrow_limit() {
        let student = Student::new("S001".to_string(), "张三".to_string());
        assert_eq!(student.borrow_limit(), 5);
        assert!(student.can_borrow());
    }

    #[test]
    fn test_teacher_borrow_limit() {
        let teacher = Teacher::new("T001".to_string(), "李老师".to_string());
        assert_eq!(teacher.borrow_limit(), 10);
        assert!(teacher.can_borrow());
    }

    #[test]
    fn test_book_borrow_and_return() {
        let mut book = Book::new(
            "978-7-111-1".to_string(),
            "Rust程序设计".to_string(),
            "张三".to_string(),
            "机械工业出版社".to_string(),
        );

        assert!(book.is_available());
        assert!(book.borrow().is_ok());
        assert!(!book.is_available());
        assert!(book.return_book().is_ok());
        assert!(book.is_available());
    }

    #[test]
    fn test_fine_calculation() {
        let calculator = StandardFineCalculator::new(1.0); // 每天1元
        assert_eq!(calculator.calculate(5), 5.0);
        assert_eq!(calculator.calculate(10), 10.0);
    }
}
```

---

## 八、思考题解答

### 8.1 为什么要先 OOA 再 OOD？

**答：**

1. **OOA（面向对象分析）** 关注"做什么"，从需求中提取对象和关系，建立问题域模型
2. **OOD（面向对象设计）** 关注"怎么做"，将分析模型转化为可实现的软件设计
3. **先分析后设计** 可以：
   - 确保设计符合业务需求
   - 避免过早陷入实现细节
   - 提高系统的可维护性和可扩展性

### 8.2 如何判断类的职责是否单一？

**答：**

1. **变化原因原则**：一个类应该只有一个引起它变化的原因
2. **高内聚**：类中的方法应该高度相关
3. **描述性测试**：用一句话描述类的职责，如果出现"和"、"或"等连接词，可能职责不单一
4. **示例**：
   - ❌ `UserManager` 处理用户CRUD + 发送邮件 + 记录日志
   - ✅ `UserService` 只处理用户业务，`EmailService` 处理邮件，`Logger` 处理日志

### 8.3 如果新增"预约"功能，如何修改类图？

**答：**

```mermaid
classDiagram
    class Reservation {
        -id: String
        -user_id: String
        -book_isbn: String
        -reservation_date: Date
        -status: ReservationStatus
        +cancel(): void
        +fulfill(): void
    }
    
    class ReservationStatus {
        <<enum>>
        PENDING
        FULFILLED
        CANCELLED
    }
    
    User "1" --> "*" Reservation : 预约
    Book "1" --> "*" Reservation : 被预约
    Reservation --> ReservationStatus
```

**修改说明**：
1. 新增 `Reservation` 类，记录预约信息
2. 新增 `ReservationStatus` 枚举，表示预约状态
3. 在 `User` 和 `Book` 之间建立新的关联关系
4. 遵循开闭原则，不修改现有类，通过新增类实现功能扩展

---

## 九、实验心得

### 9.1 收获

1. **面向对象思维**：学会了如何从需求中提取对象、定义类的职责和关系
2. **SOLID 原则**：理解了单一职责、开闭原则等设计原则在实际开发中的应用
3. **类图绘制**：掌握了使用 Mermaid 绘制类图的方法，能够清晰表达系统设计
4. **Rust 实现**：通过 Rust 的 trait 系统实现了面向对象的设计，理解了 trait 与接口的异同

### 9.2 遇到的问题与解决

| 问题 | 解决方案 |
|------|----------|
| 如何表示继承关系 | Rust 中使用 trait 实现类似接口的功能，通过 `impl Trait for Struct` 实现 |
| 关联关系的方向 | 根据实际业务语义确定，如"用户借阅图书"，箭头从用户指向借阅记录 |
| 值对象 vs 实体 | `FineCalculator` 是值对象（无标识），`Book` 是实体（有 ISBN 标识） |

### 9.3 改进建议

1. 可以添加数据库持久化层，实现真正的数据存储
2. 可以增加更多业务规则，如不同图书类型的借阅期限不同
3. 可以引入事件驱动架构，记录借阅、归还等事件

---

## 十、Git 提交记录

```bash
# 初始化项目
cargo init --name library-system

# 添加文件
git add .

# 提交实验代码
git commit -m "experiment: week-03 OOAD

- 完成面向对象分析与设计实验
- 实现 User、Student、Teacher 类
- 实现 Book、BorrowRecord 类
- 实现 FineCalculator 接口
- 绘制完整类图
- 应用 SOLID 设计原则"

# 推送到远程仓库
git push origin develop/v1.4.0
```

---

**实验完成日期**: 2026年3月17日

**自评得分**: 95/100
