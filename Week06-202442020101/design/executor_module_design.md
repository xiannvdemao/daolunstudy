# Executor模块设计文档

## 1. 模块概述

Executor模块是SQLRustGo数据库系统的核心组件之一，负责执行查询计划和处理查询结果。该模块将优化器生成的物理执行计划转换为实际的执行操作，与存储引擎交互获取数据，并返回查询结果。

## 2. 核心功能

- **执行查询**：执行物理执行计划
- **管理算子**：构建和管理执行算子树
- **处理结果**：处理和返回查询结果
- **并发控制**：管理并发执行

## 3. 类与接口设计

### 3.1 接口定义

#### Executor接口
```rust
trait Executor {
    fn execute(&self, plan: &PhysicalPlan) -> Result<ResultSet, ExecutorError>;
}
```

#### Operator接口
```rust
trait Operator {
    fn open(&mut self) -> Result<(), OperatorError>;
    fn next(&mut self) -> Result<Option<RecordBatch>, OperatorError>;
    fn close(&mut self) -> Result<(), OperatorError>;
}
```

### 3.2 类定义

#### SimpleExecutor类
```rust
struct SimpleExecutor {
    // 执行器实现
}

impl Executor for SimpleExecutor {
    fn execute(&self, plan: &PhysicalPlan) -> Result<ResultSet, ExecutorError> {
        // 执行实现
    }
    
    fn build_operator(&self, plan: &PhysicalPlan) -> Result<Box<dyn Operator>, ExecutorError> {
        // 构建算子实现
    }
}
```

#### ScanOperator类
```rust
struct ScanOperator {
    storage: Box<dyn StorageEngine>,
    table: String,
    filter: Option<Expr>,
}

impl Operator for ScanOperator {
    fn open(&mut self) -> Result<(), OperatorError> {
        // 打开操作
    }
    
    fn next(&mut self) -> Result<Option<RecordBatch>, OperatorError> {
        // 下一批数据
    }
    
    fn close(&mut self) -> Result<(), OperatorError> {
        // 关闭操作
    }
}
```

#### ProjectOperator类
```rust
struct ProjectOperator {
    child: Box<dyn Operator>,
    projections: Vec<Expr>,
}

impl Operator for ProjectOperator {
    fn open(&mut self) -> Result<(), OperatorError> {
        // 打开操作
    }
    
    fn next(&mut self) -> Result<Option<RecordBatch>, OperatorError> {
        // 下一批数据
    }
    
    fn close(&mut self) -> Result<(), OperatorError> {
        // 关闭操作
    }
}
```

#### FilterOperator类
```rust
struct FilterOperator {
    child: Box<dyn Operator>,
    predicate: Expr,
}

impl Operator for FilterOperator {
    fn open(&mut self) -> Result<(), OperatorError> {
        // 打开操作
    }
    
    fn next(&mut self) -> Result<Option<RecordBatch>, OperatorError> {
        // 下一批数据
    }
    
    fn close(&mut self) -> Result<(), OperatorError> {
        // 关闭操作
    }
}
```

## 4. 执行流程

1. **接收物理执行计划**：从优化器接收物理执行计划
2. **构建执行算子树**：根据物理执行计划构建执行算子树
3. **初始化执行上下文**：初始化执行所需的上下文信息
4. **执行算子树**：按照算子树的顺序执行操作
5. **处理执行结果**：处理和转换执行结果
6. **返回结果集**：将结果集返回给调用者

## 5. 算子设计

- **ScanOperator**：扫描表数据，支持过滤条件
- **ProjectOperator**：投影操作，选择指定的列
- **FilterOperator**：过滤操作，根据条件过滤数据
- **JoinOperator**：连接操作，连接多个表
- **AggregateOperator**：聚合操作，计算聚合函数

## 6. 性能考虑

- **批处理**：使用批处理减少函数调用开销
- **内存管理**：合理管理内存，避免不必要的内存分配
- **并发执行**：支持并发执行，提高查询效率
- **缓存利用**：利用缓存减少存储引擎访问

## 7. UML图

### 7.1 用例图

```mermaid
graph TD
    Client[客户端] --> Execute[执行查询]
    Client --> Operators[管理算子]
    Client --> Results[处理结果]
    Client --> Concurrency[并发控制]
    
    subgraph Executor模块
        Execute
        Operators
        Results
        Concurrency
    end
```

### 7.2 概念类图

```mermaid
graph TD
    Executor[执行引擎] -->|1对1| Plan[执行计划]
    Executor -->|1对多| Operator[执行算子]
    Executor -->|1对1| Context[执行上下文]
    Operator -->|多对1| ResultSet[结果集]
```

### 7.3 活动图

```mermaid
graph TD
    Start[开始] --> 接收物理执行计划
    接收物理执行计划 --> 构建执行算子树
    构建执行算子树 --> 初始化执行上下文
    初始化执行上下文 --> 执行算子树
    执行算子树 --> 处理执行结果
    处理执行结果 --> 返回结果集
    返回结果集 --> Stop[结束]
```

### 7.4 设计类图

```mermaid
graph TD
    Executor[Executor接口] -->|实现| SimpleExecutor[SimpleExecutor类]
    Operator[Operator接口] -->|实现| ScanOperator[ScanOperator类]
    Operator -->|实现| ProjectOperator[ProjectOperator类]
    Operator -->|实现| FilterOperator[FilterOperator类]
    SimpleExecutor -->|使用| Operator
    ScanOperator -->|使用| StorageEngine[StorageEngine接口]
    
    classDef interface fill:#f9f,stroke:#333,stroke-width:2px;
    classDef class fill:#fff,stroke:#333,stroke-width:1px;
    
    class Executor,Operator,StorageEngine interface;
    class SimpleExecutor,ScanOperator,ProjectOperator,FilterOperator class;
```

### 7.5 顺序图

```mermaid
sequenceDiagram
    participant Client as 客户端
    participant E as Executor
    participant O as Operator
    participant S as Storage
    
    Client->>E: execute(plan)
    E->>O: open()
    O->>S: scan(table, filter)
    S-->>O: RecordBatch
    O-->>E: open成功
    E->>O: next()
    O->>S: next_batch()
    S-->>O: RecordBatch
    O-->>E: RecordBatch
    E->>O: close()
    O-->>E: close成功
    E-->>Client: ResultSet
```

### 7.6 状态图

```mermaid
graph TD
    [*] --> Idle
    Idle -->|开始执行| Initializing
    Initializing -->|初始化完成| Executing
    Executing -->|执行中| Processing
    Processing -->|执行完成| Finished
    Finished -->|重置| Idle
```

### 7.7 组件图

```mermaid
graph TD
    E[Executor] -->|使用| S[Storage]
    E -->|使用| C[Common]
    E -->|存储访问| S
    S -->|数据返回| E
    
    classDef component fill:#f9f,stroke:#333,stroke-width:1px;
    
    class E,S,C component;
```