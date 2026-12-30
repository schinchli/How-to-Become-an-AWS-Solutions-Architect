# Serverless Architecture Diagrams in Mermaid

Visual representations of the application architecture using Mermaid diagrams.

---

## Complete System Architecture

```mermaid
graph TB
    User[👤 User Browser]
    CF[☁️ CloudFront CDN]
    WAF[🛡️ AWS WAF]
    S3Web[📦 S3 Website Bucket]
    React[⚛️ React App]
    
    User -->|HTTPS Request| CF
    CF -->|Security Check| WAF
    WAF -->|Allowed| CF
    CF -->|Cache Miss| S3Web
    S3Web -->|HTML/CSS/JS| CF
    CF -->|Cached Response| User
    User -->|Loads| React
    
    React -->|API Calls| APIG[🚪 API Gateway]
    APIG -->|Validate Token| Cognito[🔐 Cognito]
    Cognito -->|Valid ✓| APIG
    
    APIG -->|Invoke| LambdaCRUD[⚡ Lambda CRUD]
    APIG -->|Invoke| LambdaPolly[⚡ Lambda Polly]
    
    LambdaCRUD -->|Read/Write| DDB[(🗄️ DynamoDB)]
    LambdaPolly -->|Synthesize| Polly[🔊 Amazon Polly]
    Polly -->|MP3 Stream| LambdaPolly
    LambdaPolly -->|Upload| S3Audio[📦 S3 Audio Bucket]
    S3Audio -->|Public URL| React
    
    style User fill:#e1f5ff
    style CF fill:#ff9900
    style WAF fill:#dd3522
    style S3Web fill:#569a31
    style React fill:#61dafb
    style APIG fill:#ff4f8b
    style Cognito fill:#dd344c
    style LambdaCRUD fill:#ff9900
    style LambdaPolly fill:#ff9900
    style DDB fill:#527fff
    style Polly fill:#3b48cc
    style S3Audio fill:#569a31
```

---

## Authentication Flow

```mermaid
sequenceDiagram
    participant User
    participant React
    participant Cognito
    participant APIG as API Gateway
    participant Lambda
    participant DDB as DynamoDB
    
    User->>React: Enter email/password
    React->>Cognito: Sign In Request
    Cognito->>Cognito: Verify credentials
    Cognito->>Cognito: Generate JWT tokens
    Cognito-->>React: ID Token + Access Token
    React->>React: Store tokens in memory
    
    Note over User,React: User is authenticated
    
    User->>React: Click "Create Note"
    React->>APIG: POST /notes<br/>Authorization: Bearer {token}
    APIG->>Cognito: Validate token
    Cognito-->>APIG: Valid ✓ + userId
    APIG->>Lambda: Invoke with userId
    Lambda->>DDB: PutItem
    DDB-->>Lambda: Success
    Lambda-->>APIG: 201 Created
    APIG-->>React: Note created
    React->>React: Update UI
```

---

## Create Note Flow

```mermaid
flowchart TD
    A[User clicks ➕ Create Note] --> B[Fill title & content]
    B --> C[Click Add Note]
    C --> D{Form Valid?}
    D -->|No| B
    D -->|Yes| E[React: createNote function]
    
    E --> F[Get Auth Headers<br/>await getAuthHeaders]
    F --> G[Extract ID Token<br/>from Cognito session]
    G --> H[POST /notes<br/>Headers: Authorization Bearer token<br/>Body: title, content]
    
    H --> I[CloudFront Edge Location]
    I --> J{Cached?}
    J -->|No POST not cached| K[Forward to API Gateway]
    
    K --> L[AWS WAF]
    L --> M{Rate Limit OK?}
    M -->|No| N[403 Forbidden]
    M -->|Yes| O[API Gateway]
    
    O --> P[Cognito Authorizer]
    P --> Q{Token Valid?}
    Q -->|No| R[401 Unauthorized]
    Q -->|Yes| S[Extract userId from token]
    
    S --> T[Invoke Lambda CRUD]
    T --> U[Lambda Handler]
    U --> V[Generate noteId UUID]
    V --> W[Add timestamps]
    W --> X[DynamoDB PutItem]
    
    X --> Y{Success?}
    Y -->|No| Z[500 Error]
    Y -->|Yes| AA[Return 201 Created]
    
    AA --> AB[API Gateway Response]
    AB --> AC[CloudFront]
    AC --> AD[React receives response]
    AD --> AE[Update notes state]
    AE --> AF[Close modal]
    AF --> AG[Note appears in grid]
    
    style A fill:#e1f5ff
    style AG fill:#90EE90
    style N fill:#ffcccc
    style R fill:#ffcccc
    style Z fill:#ffcccc
```

---

## Text-to-Speech Flow

```mermaid
sequenceDiagram
    participant User
    participant React
    participant APIG as API Gateway
    participant Lambda as Lambda Polly
    participant Polly as Amazon Polly
    participant S3 as S3 Audio Bucket
    
    User->>React: Click 🔊 on note
    React->>React: setAudioGenerating(noteId)
    React->>APIG: POST /notes/{noteId}/audio<br/>Body: {text, voiceId}
    
    APIG->>Lambda: Invoke with text
    Lambda->>Polly: synthesizeSpeech()<br/>Text: note content<br/>VoiceId: Joanna<br/>Engine: neural
    
    Note over Polly: Generate MP3<br/>~2 seconds
    
    Polly-->>Lambda: AudioStream (MP3)
    Lambda->>S3: putObject()<br/>Key: audio/{noteId}.mp3<br/>ACL: public-read
    S3-->>Lambda: Success
    
    Lambda-->>APIG: 200 OK<br/>{audioUrl: "https://..."}
    APIG-->>React: Response
    
    React->>React: Update note state<br/>note.audioUrl = url
    React->>React: Render audio player
    User->>React: Click play
    React->>S3: Stream MP3 directly
    S3-->>React: Audio stream
    
    Note over User: 🔊 Listening to note
```

---

## CDK Deployment Flow

```mermaid
graph LR
    A[Developer] -->|cdk deploy| B[CDK CLI]
    B -->|Synthesize| C[CloudFormation Template]
    C -->|64 Resources| D[AWS CloudFormation]
    
    D -->|Create| E[S3 Buckets]
    D -->|Create| F[CloudFront]
    D -->|Create| G[WAF]
    D -->|Create| H[Cognito]
    D -->|Create| I[API Gateway]
    D -->|Create| J[Lambda Functions]
    D -->|Create| K[DynamoDB]
    D -->|Create| L[IAM Roles]
    
    E --> M[Stack Complete]
    F --> M
    G --> M
    H --> M
    I --> M
    J --> M
    K --> M
    L --> M
    
    M -->|Output| N[CloudFront URL<br/>API Endpoint<br/>User Pool ID]
    
    style A fill:#e1f5ff
    style M fill:#90EE90
    style N fill:#ffd700
```

---

## IAM Permission Model

```mermaid
graph TD
    subgraph "CRUD Lambda Role"
        CRUD[Lambda CRUD Function]
        CRUD -->|Allow| DDB_READ[dynamodb:GetItem<br/>dynamodb:Query]
        CRUD -->|Allow| DDB_WRITE[dynamodb:PutItem<br/>dynamodb:UpdateItem<br/>dynamodb:DeleteItem]
        CRUD -->|Allow| LOGS1[logs:CreateLogGroup<br/>logs:PutLogEvents]
        CRUD -->|Deny| S3_OPS[s3:*]
        CRUD -->|Deny| EC2_OPS[ec2:*]
    end
    
    subgraph "Polly Lambda Role"
        POLLY[Lambda Polly Function]
        POLLY -->|Allow| POLLY_API[polly:SynthesizeSpeech]
        POLLY -->|Allow| S3_WRITE[s3:PutObject<br/>s3:PutObjectAcl]
        POLLY -->|Allow| LOGS2[logs:CreateLogGroup<br/>logs:PutLogEvents]
        POLLY -->|Deny| DDB_OPS[dynamodb:*]
        POLLY -->|Deny| EC2_OPS2[ec2:*]
    end
    
    subgraph "CloudFront OAC"
        CF[CloudFront Distribution]
        CF -->|Allow| S3_READ[s3:GetObject]
        CF -->|Deny| S3_WRITE2[s3:PutObject]
    end
    
    style CRUD fill:#ff9900
    style POLLY fill:#ff9900
    style CF fill:#ff9900
```

---

## Data Flow: Create to Display

```mermaid
stateDiagram-v2
    [*] --> UserInput: User types note
    UserInput --> FormValidation: Submit form
    FormValidation --> APIRequest: Valid
    FormValidation --> UserInput: Invalid
    
    APIRequest --> TokenValidation: POST with JWT
    TokenValidation --> Authorized: Token valid
    TokenValidation --> Unauthorized: Token invalid
    
    Unauthorized --> [*]: 401 Error
    
    Authorized --> LambdaExecution: Invoke Lambda
    LambdaExecution --> DataProcessing: Extract userId
    DataProcessing --> DatabaseWrite: Generate noteId
    DatabaseWrite --> Success: DynamoDB PutItem
    DatabaseWrite --> Error: Write failed
    
    Error --> [*]: 500 Error
    
    Success --> APIResponse: Return note
    APIResponse --> StateUpdate: React receives
    StateUpdate --> UIRender: Update notes array
    UIRender --> [*]: Note visible
```

---

## Error Handling Flow

```mermaid
flowchart TD
    A[API Request] --> B{WAF Check}
    B -->|Rate Limit| C[403 Forbidden]
    B -->|Pass| D{Token Valid?}
    
    D -->|Expired| E[401 Unauthorized<br/>Redirect to login]
    D -->|Invalid| F[401 Unauthorized<br/>Show error]
    D -->|Valid| G{Lambda Execution}
    
    G -->|Timeout 30s| H[504 Gateway Timeout<br/>Retry with backoff]
    G -->|Success| I{DynamoDB Operation}
    
    I -->|Throttled| J[Retry with<br/>exponential backoff]
    I -->|Error| K[500 Internal Error<br/>Log to CloudWatch]
    I -->|Success| L[200 OK]
    
    J --> I
    
    C --> M[Show error message]
    E --> N[Redirect to login]
    F --> M
    H --> M
    K --> M
    L --> O[Update UI]
    
    style C fill:#ffcccc
    style E fill:#ffcccc
    style F fill:#ffcccc
    style H fill:#ffcccc
    style K fill:#ffcccc
    style L fill:#90EE90
    style O fill:#90EE90
```

---

## Cost Optimization Flow

```mermaid
graph TD
    A[User Request] --> B{CloudFront Cache}
    B -->|Hit| C[Serve from Edge<br/>$0.085/GB]
    B -->|Miss| D[Fetch from S3<br/>$0.023/GB]
    
    D --> E[Cache at Edge<br/>TTL: 1 year]
    E --> C
    
    A --> F{API Request}
    F --> G[API Gateway<br/>$3.50/1M requests]
    G --> H{Lambda Execution}
    
    H --> I[Compute Time<br/>$0.20/1M requests<br/>+ $0.0000166667/GB-sec]
    
    I --> J{DynamoDB}
    J --> K[On-Demand Pricing<br/>$1.25/1M writes<br/>$0.25/1M reads]
    
    H --> L{Polly Request?}
    L -->|Yes| M[Polly<br/>$4/1M characters]
    M --> N[Store in S3<br/>$0.023/GB]
    
    style C fill:#90EE90
    style K fill:#ffd700
    style N fill:#90EE90
```

---

## Monitoring & Logging

```mermaid
graph TB
    subgraph "Application Layer"
        Lambda1[Lambda CRUD]
        Lambda2[Lambda Polly]
        APIG[API Gateway]
    end
    
    subgraph "CloudWatch"
        Logs[CloudWatch Logs]
        Metrics[CloudWatch Metrics]
        Alarms[CloudWatch Alarms]
    end
    
    subgraph "Notifications"
        SNS[SNS Topic]
        Email[Email Alert]
    end
    
    Lambda1 -->|Execution logs| Logs
    Lambda2 -->|Execution logs| Logs
    APIG -->|Access logs| Logs
    
    Lambda1 -->|Duration, Errors| Metrics
    Lambda2 -->|Duration, Errors| Metrics
    APIG -->|4XX, 5XX, Latency| Metrics
    
    Metrics -->|Threshold breach| Alarms
    Alarms -->|Trigger| SNS
    SNS -->|Send| Email
    
    style Logs fill:#ff9900
    style Metrics fill:#ff9900
    style Alarms fill:#dd3522
    style Email fill:#90EE90
```

---

## How to View These Diagrams

### On GitHub
GitHub automatically renders Mermaid diagrams in markdown files.

### Locally
1. **VS Code**: Install "Markdown Preview Mermaid Support" extension
2. **Browser**: Use [Mermaid Live Editor](https://mermaid.live/)
3. **CLI**: Install `mermaid-cli` and run `mmdc -i file.md -o output.png`

### In Documentation Sites
Most documentation generators (Docusaurus, MkDocs, GitBook) support Mermaid natively.

---

**These diagrams help visualize:**
- System architecture
- Request flows
- Authentication process
- Error handling
- Cost optimization
- Monitoring setup
