# Parser模块设计文档

## 1. 模块概述

Parser模块是SQLRustGo数据库系统的核心组件之一，负责SQL语句的解析和语法验证。该模块将用户输入的SQL语句转换为抽象语法树（AST），为后续的查询优化和执行提供基础。

## 2. 核心功能

- **词法分析**：将SQL语句分解为词法单元（Token）
- **语法分析**：根据SQL语法规则构建抽象语法树（AST）
- **SQL验证**：检查SQL语句的语法和语义正确性
- **AST生成**：生成结构化的抽象语法树，便于后续处理

## 3. 类与接口设计

### 3.1 接口定义

#### Lexer接口
```rust
trait Lexer {
    fn tokenize(&self, sql: &str) -> Result<Vec<Token>, LexError>;
}
```

#### Parser接口
```rust
trait Parser {
    fn parse(&self, tokens: &[Token]) -> Result<AST, ParseError>;
    fn validate(&self, ast: &AST) -> Result<(), ValidationError>;
}
```

### 3.2 类定义

#### SqlLexer类
```rust
struct SqlLexer {
    keywords: HashSet<String>,
    symbols: HashSet<char>,
}

impl Lexer for SqlLexer {
    fn tokenize(&self, sql: &str) -> Result<Vec<Token>, LexError> {
        // 词法分析实现
    }
}
```

#### SqlParser类
```rust
struct SqlParser {
    lexer: Box<dyn Lexer>,
}

impl Parser for SqlParser {
    fn parse(&self, tokens: &[Token]) -> Result<AST, ParseError> {
        // 语法分析实现
    }
    
    fn validate(&self, ast: &AST) -> Result<(), ValidationError> {
        // 验证实现
    }
}
```

#### Token类
```rust
struct Token {
    token_type: TokenType,
    value: String,
    position: Position,
}
```

#### AST类
```rust
struct AST {
    root: Box<dyn Node>,
    statements: Vec<Box<dyn Node>>,
}

impl AST {
    fn accept(&self, visitor: &mut dyn Visitor) -> Result<(), Error> {
        // 访问者模式实现
    }
}
```

## 4. 执行流程

1. **接收SQL语句**：从客户端接收原始SQL语句
2. **词法分析**：调用Lexer接口的tokenize方法，将SQL语句转换为Token流
3. **语法分析**：调用Parser接口的parse方法，根据Token流构建AST
4. **SQL验证**：调用Parser接口的validate方法，检查AST的语法和语义正确性
5. **返回AST**：将验证通过的AST返回给调用者

## 5. 异常处理

- **LexError**：词法分析错误，如无效字符、未闭合的字符串等
- **ParseError**：语法分析错误，如语法结构不正确、缺少关键字等
- **ValidationError**：语义验证错误，如表不存在、列不存在等

## 6. 性能考虑

- **词法分析优化**：使用有限状态机提高词法分析效率
- **语法分析优化**：使用递归下降分析器提高语法分析效率
- **内存管理**：合理使用内存，避免不必要的内存分配
- **错误处理**：提供详细的错误信息，便于用户调试

## 7. UML图

### 7.1 用例图

```mermaid
graph TD
    Client[客户端] --> Lexical[词法分析]
    Client --> Syntax[语法分析]
    Client --> AST[生成AST]
    Client --> Validation[SQL验证]
    
    subgraph Parser模块
        Lexical
        Syntax
        AST
        Validation
    end
```

### 7.2 概念类图

```mermaid
graph TD
    SQL[SQL语句] -->|1对多| Token[词法单元]
    Token -->|多对1| AST[抽象语法树]
    AST -->|1对多| Node[语法节点]
    Error[语法错误] -->|多对1| AST
```

### 7.3 活动图

```mermaid
graph TD
    Start[开始] --> 接收SQL语句
    接收SQL语句 --> 词法分析生成Token流
    词法分析生成Token流 --> 语法正确{语法正确?}
    语法正确 -->|是| 语法分析构建AST
    语法正确 -->|否| 生成语法错误
    语法分析构建AST --> 语义正确{语义正确?}
    语义正确 -->|是| 输出AST
    语义正确 -->|否| 生成语义错误
    输出AST --> Stop[结束]
    生成语法错误 --> Stop
    生成语义错误 --> Stop
```

### 7.4 设计类图

```mermaid
graph TD
    Lexer[Lexer接口] -->|实现| SqlLexer[SqlLexer类]
    Parser[Parser接口] -->|实现| SqlParser[SqlParser类]
    SqlParser -->|使用| Lexer
    SqlParser -->|生成| AST[AST类]
    AST -->|包含| Token[Token类]
    
    classDef interface fill:#f9f,stroke:#333,stroke-width:2px;
    classDef class fill:#fff,stroke:#333,stroke-width:1px;
    
    class Lexer,Parser interface;
    class SqlLexer,SqlParser,Token,AST class;
```

### 7.5 顺序图

```mermaid
sequenceDiagram
    participant Client as 客户端
    participant P as Parser
    participant L as Lexer
    participant A as AST
    
    Client->>P: parse("SELECT * FROM users")
    P->>L: tokenize("SELECT * FROM users")
    L-->>P: [Token流]
    P->>P: 语法分析
    P->>A: 构建AST
    A-->>P: 返回AST
    P-->>Client: 返回AST
```

### 7.6 状态图

```mermaid
graph TD
    [*] --> Idle
    Idle -->|开始词法分析| Tokenizing
    Tokenizing -->|词法分析完成| Parsing
    Parsing -->|语法分析完成| Validating
    Validating -->|验证通过| Success
    Validating -->|验证失败| Error
    Error -->|重置| Idle
    Success -->|重置| Idle
```

### 7.7 组件图

```mermaid
graph TD
    P[Parser] -->|使用| C[Common]
    P -->|Token定义| C
    P -->|错误处理| C
    
    classDef component fill:#f9f,stroke:#333,stroke-width:1px;
    
    class P,C component;
```