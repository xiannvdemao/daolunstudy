# Storage模块设计文档

## 1. 模块概述

Storage模块是SQLRustGo数据库系统的核心组件之一，负责数据的存储和管理。该模块提供数据的读取、写入、扫描等操作，同时支持事务处理和并发控制。

## 2. 核心功能

- **读取数据**：根据键读取数据
- **写入数据**：写入新数据或更新现有数据
- **扫描数据**：根据条件扫描数据
- **管理表结构**：创建和管理表结构
- **事务处理**：支持事务的开始、提交和回滚
- **并发控制**：管理并发访问

## 3. 类与接口设计

### 3.1 接口定义

#### StorageEngine接口
```rust
trait StorageEngine {
    fn read(&self, table: &str, key: &Key) -> Result<Record, StorageError>;
    fn write(&self, table: &str, record: Record) -> Result<(), StorageError>;
    fn scan(&self, table: &str, filter: Option<&Expr>) -> Result<ScanIterator, StorageError>;
    fn create_table(&self, name: &str, schema: &Schema) -> Result<(), StorageError>;
    fn begin_transaction(&self) -> Result<TransactionId, StorageError>;
    fn commit_transaction(&self, tx_id: TransactionId) -> Result<(), StorageError>;
    fn rollback_transaction(&self, tx_id: TransactionId) -> Result<(), StorageError>;
}
```

### 3.2 类定义

#### MemoryStorage类
```rust
struct MemoryStorage {
    tables: HashMap<String, Table>,
    transactions: HashMap<TransactionId, Transaction>,
}

impl StorageEngine for MemoryStorage {
    fn read(&self, table: &str, key: &Key) -> Result<Record, StorageError> {
        // 读取实现
    }
    
    fn write(&self, table: &str, record: Record) -> Result<(), StorageError> {
        // 写入实现
    }
    
    fn scan(&self, table: &str, filter: Option<&Expr>) -> Result<ScanIterator, StorageError> {
        // 扫描实现
    }
    
    fn create_table(&self, name: &str, schema: &Schema) -> Result<(), StorageError> {
        // 创建表实现
    }
    
    fn begin_transaction(&self) -> Result<TransactionId, StorageError> {
        // 开始事务实现
    }
    
    fn commit_transaction(&self, tx_id: TransactionId) -> Result<(), StorageError> {
        // 提交事务实现
    }
    
    fn rollback_transaction(&self, tx_id: TransactionId) -> Result<(), StorageError> {
        // 回滚事务实现
    }
}
```

#### FileStorage类
```rust
struct FileStorage {
    data_dir: String,
    buffer_pool: BufferPool,
    tables: HashMap<String, Table>,
}

impl StorageEngine for FileStorage {
    fn read(&self, table: &str, key: &Key) -> Result<Record, StorageError> {
        // 读取实现
    }
    
    fn write(&self, table: &str, record: Record) -> Result<(), StorageError> {
        // 写入实现
    }
    
    fn scan(&self, table: &str, filter: Option<&Expr>) -> Result<ScanIterator, StorageError> {
        // 扫描实现
    }
    
    fn create_table(&self, name: &str, schema: &Schema) -> Result<(), StorageError> {
        // 创建表实现
    }
    
    fn begin_transaction(&self) -> Result<TransactionId, StorageError> {
        // 开始事务实现
    }
    
    fn commit_transaction(&self, tx_id: TransactionId) -> Result<(), StorageError> {
        // 提交事务实现
    }
    
    fn rollback_transaction(&self, tx_id: TransactionId) -> Result<(), StorageError> {
        // 回滚事务实现
    }
}
```

#### BufferPool类
```rust
struct BufferPool {
    frames: Vec<Page>,
    lru: LruCache,
}

impl BufferPool {
    fn get_page(&self, page_id: PageId) -> Result<&Page, BufferPoolError> {
        // 获取页面实现
    }
    
    fn put_page(&self, page: Page) -> Result<(), BufferPoolError> {
        // 放置页面实现
    }
    
    fn flush_all(&self) -> Result<(), BufferPoolError> {
        // 刷新所有页面实现
    }
}
```

## 4. 执行流程

1. **接收存储请求**：从执行器接收存储请求
2. **判断请求类型**：根据请求类型执行相应操作
3. **执行操作**：执行读取、写入、扫描或元数据操作
4. **返回结果**：将操作结果返回给调用者

## 5. 事务处理

- **开始事务**：创建新的事务并分配事务ID
- **执行操作**：在事务中执行各种操作
- **提交事务**：将事务中的操作持久化
- **回滚事务**：撤销事务中的操作

## 6. 性能考虑

- **缓冲池**：使用缓冲池减少磁盘I/O
- **索引**：使用索引提高查询效率
- **批处理**：使用批处理减少操作开销
- **并发控制**：使用锁机制管理并发访问

## 7. UML图

### 7.1 用例图

```mermaid
graph TD
    Executor[Executor] --> Read[读取数据]
    Executor --> Write[写入数据]
    Executor --> Scan[扫描数据]
    Executor --> Schema[管理表结构]
    
    subgraph Storage模块
        Read
        Write
        Scan
        Schema
    end
```

### 7.2 概念类图

```mermaid
graph TD
    StorageEngine[存储引擎] -->|1对多| Table[表]
    Table -->|1对多| Index[索引]
    Table -->|1对多| Page[页面]
    StorageEngine -->|1对1| BufferPool[缓冲池]
    StorageEngine -->|1对多| Transaction[事务]
```

### 7.3 活动图

```mermaid
graph TD
    Start[开始] --> 接收存储请求
    接收存储请求 --> 请求类型{请求类型?}
    请求类型 -->|读操作| 读取
    请求类型 -->|写操作| 写入
    请求类型 -->|扫描操作| 扫描
    请求类型 -->|元数据操作| 管理
    读取 --> 执行相应操作
    写入 --> 执行相应操作
    扫描 --> 执行相应操作
    管理 --> 执行相应操作
    执行相应操作 --> 返回结果
    返回结果 --> Stop[结束]
```

### 7.4 设计类图

```mermaid
graph TD
    StorageEngine[StorageEngine接口] -->|实现| MemoryStorage[MemoryStorage类]
    StorageEngine -->|实现| FileStorage[FileStorage类]
    FileStorage -->|使用| BufferPool[BufferPool类]
    
    classDef interface fill:#f9f,stroke:#333,stroke-width:2px;
    classDef class fill:#fff,stroke:#333,stroke-width:1px;
    
    class StorageEngine interface;
    class MemoryStorage,FileStorage,BufferPool class;
```

### 7.5 顺序图

```mermaid
sequenceDiagram
    participant Executor as Executor
    participant S as StorageEngine
    participant BP as BufferPool
    participant T as Table
    
    Executor->>S: read("users", key)
    S->>T: get_record(key)
    T->>BP: get_page(page_id)
    BP-->>T: Page
    T-->>S: Record
    S-->>Executor: Record
```

### 7.6 状态图

```mermaid
graph TD
    [*] --> Idle
    Idle -->|读请求| Reading
    Idle -->|写请求| Writing
    Idle -->|扫描请求| Scanning
    Idle -->|元数据请求| Managing
    Reading -->|读完成| Idle
    Writing -->|写完成| Idle
    Scanning -->|扫描完成| Idle
    Managing -->|管理完成| Idle
```

### 7.7 组件图

```mermaid
graph TD
    S[Storage] -->|使用| E[Executor]
    S -->|使用| C[Common]
    E -->|存储操作| S
    S -->|数据返回| E
    
    classDef component fill:#f9f,stroke:#333,stroke-width:1px;
    
    class S,E,C component;
```