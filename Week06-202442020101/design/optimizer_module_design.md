# Optimizer模块设计文档

## 1. 模块概述

Optimizer模块是SQLRustGo数据库系统的核心组件之一，负责查询优化和执行计划生成。该模块将解析器生成的抽象语法树（AST）转换为高效的执行计划，以提高查询执行的效率。

## 2. 核心功能

- **逻辑优化**：应用优化规则，如谓词下推、常量折叠等
- **物理优化**：生成候选物理执行计划
- **成本估算**：计算每个执行计划的成本
- **索引选择**：选择合适的索引以提高查询性能

## 3. 类与接口设计

### 3.1 接口定义

#### Optimizer接口
```rust
trait Optimizer {
    fn optimize(&self, logical_plan: &LogicalPlan) -> Result<PhysicalPlan, OptimizeError>;
}
```

#### LogicalOptimizer接口
```rust
trait LogicalOptimizer {
    fn optimize(&self, logical_plan: &LogicalPlan) -> Result<LogicalPlan, OptimizeError>;
}
```

#### PhysicalOptimizer接口
```rust
trait PhysicalOptimizer {
    fn optimize(&self, logical_plan: &LogicalPlan) -> Result<PhysicalPlan, OptimizeError>;
}
```

### 3.2 类定义

#### RuleBasedOptimizer类
```rust
struct RuleBasedOptimizer {
    rules: Vec<Box<dyn OptimizationRule>>,
}

impl LogicalOptimizer for RuleBasedOptimizer {
    fn optimize(&self, logical_plan: &LogicalPlan) -> Result<LogicalPlan, OptimizeError> {
        // 规则优化实现
    }
}
```

#### CostBasedOptimizer类
```rust
struct CostBasedOptimizer {
    cost_model: Box<dyn CostModel>,
    statistics: Box<dyn StatisticsProvider>,
}

impl PhysicalOptimizer for CostBasedOptimizer {
    fn optimize(&self, logical_plan: &LogicalPlan) -> Result<PhysicalPlan, OptimizeError> {
        // 成本优化实现
    }
}
```

#### OptimizationRule类
```rust
struct OptimizationRule {
    // 规则实现
}

impl OptimizationRule {
    fn apply(&self, plan: &mut LogicalPlan) -> bool {
        // 应用规则
    }
}
```

#### CostModel类
```rust
struct CostModel {
    // 成本模型实现
}

impl CostModel {
    fn calculate_cost(&self, plan: &PhysicalPlan) -> f64 {
        // 计算成本
    }
}
```

## 4. 执行流程

1. **接收逻辑执行计划**：从规划器接收逻辑执行计划
2. **应用逻辑优化规则**：调用RuleBasedOptimizer进行逻辑优化
3. **生成候选物理计划**：基于优化后的逻辑计划生成多个候选物理计划
4. **计算每个计划的成本**：使用CostModel计算每个候选计划的成本
5. **选择成本最低的计划**：选择成本最低的物理执行计划
6. **返回物理执行计划**：将优化后的物理执行计划返回给调用者

## 5. 优化策略

- **规则优化**：基于预定义的规则进行逻辑优化，如谓词下推、常量折叠、表达式简化等
- **成本优化**：基于统计信息和成本模型选择最优的物理执行计划
- **索引选择**：根据查询条件选择合适的索引，提高查询效率

## 6. 性能考虑

- **优化算法效率**：确保优化过程本身高效，避免优化时间过长
- **统计信息准确性**：保持统计信息的准确性，以提高成本估算的精度
- **内存使用**：合理使用内存，避免不必要的内存分配
- **可扩展性**：设计可扩展的优化框架，便于添加新的优化规则

## 7. UML图

### 7.1 用例图

```mermaid
graph TD
    Planner[Planner] --> Logical[逻辑优化]
    Planner --> Physical[物理优化]
    Planner --> Cost[成本估算]
    Planner --> Index[索引选择]
    
    subgraph Optimizer模块
        Logical
        Physical
        Cost
        Index
    end
```

### 7.2 概念类图

```mermaid
graph TD
    LogicalPlan[逻辑执行计划] -->|1对多| Rule[优化规则]
    LogicalPlan -->|1对1| PhysicalPlan[物理执行计划]
    PhysicalPlan -->|1对1| CostModel[成本模型]
    CostModel -->|1对1| Statistics[统计信息]
```

### 7.3 活动图

```mermaid
graph TD
    Start[开始] --> 接收逻辑执行计划
    接收逻辑执行计划 --> 应用逻辑优化规则
    应用逻辑优化规则 --> 生成候选物理计划
    生成候选物理计划 --> 计算每个计划的成本
    计算每个计划的成本 --> 选择成本最低的计划
    选择成本最低的计划 --> 输出物理执行计划
    输出物理执行计划 --> Stop[结束]
```

### 7.4 设计类图

```mermaid
graph TD
    Optimizer[Optimizer接口] -->|实现| RuleBasedOptimizer[RuleBasedOptimizer类]
    Optimizer -->|实现| CostBasedOptimizer[CostBasedOptimizer类]
    LogicalOptimizer[LogicalOptimizer接口] -->|实现| RuleBasedOptimizer
    PhysicalOptimizer[PhysicalOptimizer接口] -->|实现| CostBasedOptimizer
    RuleBasedOptimizer -->|使用| OptimizationRule[OptimizationRule类]
    CostBasedOptimizer -->|使用| CostModel[CostModel类]
    CostBasedOptimizer -->|使用| StatisticsProvider[StatisticsProvider接口]
    
    classDef interface fill:#f9f,stroke:#333,stroke-width:2px;
    classDef class fill:#fff,stroke:#333,stroke-width:1px;
    
    class Optimizer,LogicalOptimizer,PhysicalOptimizer,StatisticsProvider interface;
    class RuleBasedOptimizer,CostBasedOptimizer,OptimizationRule,CostModel class;
```

### 7.5 顺序图

```mermaid
sequenceDiagram
    participant Planner as Planner
    participant O as Optimizer
    participant LO as LogicalOptimizer
    participant PO as PhysicalOptimizer
    
    Planner->>O: optimize(logical_plan)
    O->>LO: optimize(logical_plan)
    LO-->>O: optimized_logical_plan
    O->>PO: optimize(optimized_logical_plan)
    PO-->>O: physical_plan
    O-->>Planner: physical_plan
```

### 7.6 状态图

```mermaid
graph TD
    [*] --> Idle
    Idle -->|开始逻辑优化| LogicalOptimizing
    LogicalOptimizing -->|逻辑优化完成| PhysicalOptimizing
    PhysicalOptimizing -->|物理计划生成完成| CostCalculating
    CostCalculating -->|成本计算完成| Finished
    Finished -->|重置| Idle
```

### 7.7 组件图

```mermaid
graph TD
    O[Optimizer] -->|使用| PL[Planner]
    O -->|使用| C[Common]
    PL -->|逻辑执行计划| O
    O -->|物理执行计划| PL
    
    classDef component fill:#f9f,stroke:#333,stroke-width:1px;
    
    class O,PL,C component;
```