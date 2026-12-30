# How AWS Serverless Services Interact: Request Flow Diagrams

Visual representations of how AWS services communicate in this application.

---

## 1. High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         USER BROWSER                             │
│                    (React Application)                           │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      CLOUDFRONT CDN                              │
│                   (Global Edge Locations)                        │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                    AWS WAF                                │  │
│  │  • Rate Limiting (2000 req/5min)                         │  │
│  │  • OWASP Top 10 Protection                               │  │
│  │  • SQL Injection Prevention                              │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────┬────────────────────────────────────┘
                             │
                ┌────────────┴────────────┐
                │                         │
                ▼                         ▼
┌───────────────────────┐   ┌──────────────────────────┐
│    S3 WEBSITE         │   │   API GATEWAY            │
│  (Static Files)       │   │  (REST API)              │
│                       │   │                          │
│  • index.html         │   │  ┌────────────────────┐ │
│  • CSS/JS bundles     │   │  │ Cognito Authorizer│ │
│  • Images             │   │  └────────┬───────────┘ │
└───────────────────────┘   └───────────┼──────────────┘
                                        │
                                        ▼
                            ┌───────────────────────┐
                            │  COGNITO USER POOL    │
                            │  (Authentication)     │
                            │                       │
                            │  • User Directory     │
                            │  • Password Hashing   │
                            │  • JWT Token Gen      │
                            └───────────────────────┘
                                        │
                                        ▼
                            ┌───────────────────────┐
                            │   LAMBDA FUNCTIONS    │
                            │                       │
                            │  ┌─────────────────┐ │
                            │  │  CRUD Lambda    │ │
                            │  └────────┬────────┘ │
                            │           │          │
                            │  ┌────────▼────────┐ │
                            │  │  Polly Lambda   │ │
                            │  └─────────────────┘ │
                            └───────────┬───────────┘
                                        │
                        ┌───────────────┴───────────────┐
                        │                               │
                        ▼                               ▼
            ┌───────────────────┐         ┌──────────────────────┐
            │   DYNAMODB        │         │   AMAZON POLLY       │
            │  (TodoNotes)      │         │  (Text-to-Speech)    │
            │                   │         │                      │
            │  • noteId (PK)    │         │  • Neural Voices     │
            │  • userId (SK)    │         │  • MP3 Generation    │
            │  • title          │         └──────────┬───────────┘
            │  • content        │                    │
            │  • timestamps     │                    ▼
            └───────────────────┘         ┌──────────────────────┐
                                          │   S3 AUDIO BUCKET    │
                                          │  (MP3 Files)         │
                                          │                      │
                                          │  • Public Read       │
                                          │  • audio/*.mp3       │
                                          └──────────────────────┘
```

---

## 2. Authentication Flow

```
┌──────────────┐
│  User Opens  │
│  Website     │
└──────┬───────┘
       │
       ▼
┌──────────────────────────┐
│  CloudFront serves       │
│  React App from S3       │
└──────┬───────────────────┘
       │
       ▼
┌──────────────────────────┐
│  User sees Login Page    │
│  (Amplify UI Component)  │
└──────┬───────────────────┘
       │
       │ User enters email/password
       ▼
┌──────────────────────────────────┐
│  Cognito User Pool               │
│                                  │
│  1. Verify credentials           │
│  2. Check password hash          │
│  3. Generate JWT tokens          │
│     • ID Token (identity)        │
│     • Access Token (permissions) │
│     • Refresh Token (renew)      │
└──────┬───────────────────────────┘
       │
       │ Tokens returned
       ▼
┌──────────────────────────────────┐
│  React App stores tokens         │
│  (in memory, not localStorage)   │
└──────┬───────────────────────────┘
       │
       │ User clicks "Create Note"
       ▼
┌──────────────────────────────────┐
│  API Request with Authorization  │
│  Header: Bearer <ID-Token>       │
└──────┬───────────────────────────┘
       │
       ▼
┌──────────────────────────────────┐
│  API Gateway Cognito Authorizer  │
│                                  │
│  1. Extract token from header    │
│  2. Verify signature with Cognito│
│  3. Check expiration             │
│  4. Extract userId from token    │
└──────┬───────────────────────────┘
       │
       │ Token valid ✓
       ▼
┌──────────────────────────────────┐
│  Lambda receives event with:     │
│  • userId (from token)           │
│  • Request body                  │
│  • HTTP method                   │
└──────────────────────────────────┘
```

---

## 3. Create Note Flow (Detailed)

```
USER ACTION: Click "➕" button
       │
       ▼
┌─────────────────────────────────────────┐
│  React Component                        │
│  const createNote = async (e) => {      │
│    e.preventDefault();                  │
│    const headers = await getAuthHeaders();│
│    await axios.post(API_URL, data, {headers});│
│  }                                      │
└─────────────────┬───────────────────────┘
                  │
                  │ POST /notes
                  │ Headers: { Authorization: "Bearer eyJ..." }
                  │ Body: { title: "...", content: "..." }
                  ▼
┌─────────────────────────────────────────┐
│  CloudFront Edge Location               │
│  (Nearest to user)                      │
│                                         │
│  • Check cache (POST not cached)        │
│  • Forward to origin (API Gateway)      │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  AWS WAF                                │
│                                         │
│  ✓ Rate limit check (< 2000/5min?)     │
│  ✓ SQL injection scan                   │
│  ✓ XSS attack scan                      │
│  ✓ Request size check                   │
└─────────────────┬───────────────────────┘
                  │
                  │ Request allowed
                  ▼
┌─────────────────────────────────────────┐
│  API Gateway                            │
│                                         │
│  Step 1: CORS Preflight                 │
│    • Check Origin header                │
│    • Return CORS headers                │
│                                         │
│  Step 2: Cognito Authorization          │
│    • Extract Bearer token               │
│    • Call Cognito to verify             │
│    • Get userId from token claims       │
│                                         │
│  Step 3: Request Validation             │
│    • Validate JSON schema               │
│    • Check required fields              │
│                                         │
│  Step 4: Invoke Lambda                  │
│    • Add userId to event                │
│    • Set timeout (30s)                  │
└─────────────────┬───────────────────────┘
                  │
                  │ Lambda Event:
                  │ {
                  │   httpMethod: "POST",
                  │   body: "{\"title\":\"...\",\"content\":\"...\"}",
                  │   requestContext: {
                  │     authorizer: { claims: { sub: "userId" } }
                  │   }
                  │ }
                  ▼
┌─────────────────────────────────────────┐
│  CRUD Lambda Function                   │
│                                         │
│  const handler = async (event) => {     │
│    // 1. Parse request                  │
│    const userId = event.requestContext  │
│      .authorizer.claims.sub;            │
│    const { title, content } =           │
│      JSON.parse(event.body);            │
│                                         │
│    // 2. Generate IDs                   │
│    const noteId = uuid();               │
│    const timestamp = Date.now();        │
│                                         │
│    // 3. Create item                    │
│    const item = {                       │
│      noteId, userId, title, content,    │
│      createdAt: timestamp,              │
│      updatedAt: timestamp               │
│    };                                   │
│                                         │
│    // 4. Save to DynamoDB               │
│    await dynamodb.put({                 │
│      TableName: 'TodoNotes',            │
│      Item: item                         │
│    }).promise();                        │
│                                         │
│    // 5. Return response                │
│    return {                             │
│      statusCode: 201,                   │
│      body: JSON.stringify(item)         │
│    };                                   │
│  }                                      │
└─────────────────┬───────────────────────┘
                  │
                  │ DynamoDB PutItem Request
                  ▼
┌─────────────────────────────────────────┐
│  DynamoDB Table: TodoNotes              │
│                                         │
│  Partition Key: noteId                  │
│  Sort Key: userId                       │
│                                         │
│  Item Written:                          │
│  {                                      │
│    noteId: "abc-123",                   │
│    userId: "user-xyz",                  │
│    title: "Team Meeting",               │
│    content: "Discuss Q1 goals...",      │
│    createdAt: 1709123456789,            │
│    updatedAt: 1709123456789             │
│  }                                      │
│                                         │
│  GSI: userId-createdAt-index            │
│  (For querying all user notes)          │
└─────────────────┬───────────────────────┘
                  │
                  │ Success response
                  ▼
┌─────────────────────────────────────────┐
│  Lambda returns to API Gateway          │
│  {                                      │
│    statusCode: 201,                     │
│    headers: {                           │
│      'Access-Control-Allow-Origin': '*' │
│    },                                   │
│    body: "{\"noteId\":\"abc-123\",...}" │
│  }                                      │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  API Gateway processes response         │
│  • Add CORS headers                     │
│  • Log to CloudWatch                    │
│  • Return to CloudFront                 │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  CloudFront forwards to browser         │
└─────────────────┬───────────────────────┘
                  │
                  │ HTTP 201 Created
                  │ Body: { noteId, title, content, ... }
                  ▼
┌─────────────────────────────────────────┐
│  React App receives response            │
│                                         │
│  setNotes([...notes, newNote]);         │
│  setNewNote({ title: '', content: '' });│
│  setShowCreateModal(false);             │
│                                         │
│  UI updates immediately                 │
└─────────────────────────────────────────┘
```

---

## 4. Text-to-Speech Flow

```
USER ACTION: Click 🔊 on note
       │
       ▼
┌─────────────────────────────────────────┐
│  React: generateAudio(noteId, content)  │
│  POST /notes/{noteId}/audio             │
│  Body: { text: "...", voiceId: "Joanna" }│
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  API Gateway → WAF → Cognito            │
│  (Same auth flow as above)              │
└─────────────────┬───────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────┐
│  Polly Lambda Function                  │
│                                         │
│  const handler = async (event) => {     │
│    const { noteId } = event.pathParameters;│
│    const { text, voiceId } = JSON.parse(│
│      event.body                         │
│    );                                   │
│                                         │
│    // 1. Call Amazon Polly              │
│    const pollyParams = {                │
│      Text: text,                        │
│      VoiceId: voiceId,                  │
│      OutputFormat: 'mp3',               │
│      Engine: 'neural'                   │
│    };                                   │
│                                         │
│    const audioStream = await polly      │
│      .synthesizeSpeech(pollyParams)     │
│      .promise();                        │
│                                         │
│    // 2. Upload to S3                   │
│    await s3.putObject({                 │
│      Bucket: 'todonotes-audio-*',       │
│      Key: `audio/${noteId}.mp3`,        │
│      Body: audioStream.AudioStream,     │
│      ContentType: 'audio/mpeg',         │
│      ACL: 'public-read'                 │
│    }).promise();                        │
│                                         │
│    // 3. Return URL                     │
│    const url = `https://bucket.s3...`; │
│    return {                             │
│      statusCode: 200,                   │
│      body: JSON.stringify({ audioUrl: url })│
│    };                                   │
│  }                                      │
└─────────────────┬───────────────────────┘
                  │
                  ├─────────────────┐
                  │                 │
                  ▼                 ▼
┌──────────────────────┐  ┌──────────────────────┐
│  Amazon Polly        │  │  S3 Audio Bucket     │
│                      │  │                      │
│  Input:              │  │  File:               │
│  "Discuss Q1 goals"  │  │  audio/abc-123.mp3   │
│                      │  │                      │
│  Processing:         │  │  Permissions:        │
│  • Neural TTS        │  │  • Public Read       │
│  • Voice: Joanna     │  │  • CORS enabled      │
│  • Format: MP3       │  │                      │
│                      │  │  URL:                │
│  Output:             │  │  https://bucket.s3   │
│  Audio stream (MP3)  │  │  .amazonaws.com/     │
│  ~50KB for 100 chars │  │  audio/abc-123.mp3   │
└──────────────────────┘  └──────────────────────┘
                  │
                  │ audioUrl returned
                  ▼
┌─────────────────────────────────────────┐
│  React App receives URL                 │
│                                         │
│  setNotes(notes.map(note =>             │
│    note.noteId === noteId               │
│      ? { ...note, audioUrl: url }       │
│      : note                             │
│  ));                                    │
│                                         │
│  Renders: <audio controls src={url} /> │
└─────────────────┬───────────────────────┘
                  │
                  │ User clicks play
                  ▼
┌─────────────────────────────────────────┐
│  Browser streams MP3 from S3            │
│  (Direct connection, no Lambda)         │
└─────────────────────────────────────────┘
```

---

## 5. IAM Permission Flow

```
┌─────────────────────────────────────────┐
│  IAM Roles & Policies                   │
└─────────────────────────────────────────┘

CRUD Lambda Role
├── Policy: DynamoDB Access
│   ├── Action: dynamodb:PutItem
│   ├── Action: dynamodb:GetItem
│   ├── Action: dynamodb:UpdateItem
│   ├── Action: dynamodb:DeleteItem
│   ├── Action: dynamodb:Query
│   └── Resource: arn:aws:dynamodb:*:*:table/TodoNotes
│
└── Policy: CloudWatch Logs
    ├── Action: logs:CreateLogGroup
    ├── Action: logs:CreateLogStream
    └── Action: logs:PutLogEvents

Polly Lambda Role
├── Policy: Polly Access
│   ├── Action: polly:SynthesizeSpeech
│   └── Resource: *
│
├── Policy: S3 Audio Bucket
│   ├── Action: s3:PutObject
│   ├── Action: s3:PutObjectAcl
│   └── Resource: arn:aws:s3:::todonotes-audio-*/audio/*
│
└── Policy: CloudWatch Logs
    └── (same as above)

API Gateway Role
├── Policy: Lambda Invoke
│   ├── Action: lambda:InvokeFunction
│   └── Resource: arn:aws:lambda:*:*:function:TodoNotes-*
│
└── Policy: CloudWatch Logs
    └── (same as above)

CloudFront OAC (Origin Access Control)
└── Policy: S3 Website Bucket Read
    ├── Action: s3:GetObject
    └── Resource: arn:aws:s3:::todonotes-website-*/*

Cognito Identity Pool
└── Authenticated Role
    └── Policy: API Gateway Invoke
        ├── Action: execute-api:Invoke
        └── Resource: arn:aws:execute-api:*:*:*/*/notes/*
```

---

## 6. Data Flow Diagram

```
┌──────────────────────────────────────────────────────────────┐
│                     DATA LIFECYCLE                            │
└──────────────────────────────────────────────────────────────┘

1. USER INPUT
   ┌─────────────────┐
   │ User types note │
   │ Title: "Meeting"│
   │ Content: "..."  │
   └────────┬────────┘
            │
            ▼
2. FRONTEND PROCESSING
   ┌─────────────────────────┐
   │ React validates input   │
   │ • Title required        │
   │ • Content required      │
   │ • Max length checks     │
   └────────┬────────────────┘
            │
            ▼
3. API REQUEST
   ┌─────────────────────────┐
   │ HTTP POST /notes        │
   │ Headers:                │
   │   Authorization: Bearer │
   │ Body:                   │
   │   { title, content }    │
   └────────┬────────────────┘
            │
            ▼
4. AUTHENTICATION
   ┌─────────────────────────┐
   │ Cognito verifies token  │
   │ Extracts userId         │
   └────────┬────────────────┘
            │
            ▼
5. LAMBDA PROCESSING
   ┌─────────────────────────┐
   │ Generate noteId (UUID)  │
   │ Add timestamps          │
   │ Combine with userId     │
   └────────┬────────────────┘
            │
            ▼
6. DATABASE WRITE
   ┌─────────────────────────────────┐
   │ DynamoDB Item:                  │
   │ {                               │
   │   noteId: "abc-123",            │
   │   userId: "user-xyz",           │
   │   title: "Meeting",             │
   │   content: "Discuss...",        │
   │   createdAt: 1709123456789,     │
   │   updatedAt: 1709123456789      │
   │ }                               │
   │                                 │
   │ Indexes:                        │
   │ • Primary: noteId + userId      │
   │ • GSI: userId + createdAt       │
   └────────┬────────────────────────┘
            │
            ▼
7. RESPONSE
   ┌─────────────────────────┐
   │ Return created item     │
   │ Status: 201 Created     │
   └────────┬────────────────┘
            │
            ▼
8. UI UPDATE
   ┌─────────────────────────┐
   │ React adds to state     │
   │ Note appears in grid    │
   │ Modal closes            │
   └─────────────────────────┘

OPTIONAL: TEXT-TO-SPEECH
            │
            │ User clicks 🔊
            ▼
   ┌─────────────────────────┐
   │ POST /notes/{id}/audio  │
   └────────┬────────────────┘
            │
            ▼
   ┌─────────────────────────┐
   │ Polly generates MP3     │
   │ Size: ~50KB per 100 chars│
   └────────┬────────────────┘
            │
            ▼
   ┌─────────────────────────┐
   │ Upload to S3            │
   │ Key: audio/{noteId}.mp3 │
   │ ACL: public-read        │
   └────────┬────────────────┘
            │
            ▼
   ┌─────────────────────────┐
   │ Return S3 URL           │
   └────────┬────────────────┘
            │
            ▼
   ┌─────────────────────────┐
   │ Browser plays audio     │
   │ <audio controls />      │
   └─────────────────────────┘
```

---

## 7. Error Handling Flow

```
┌──────────────────────────────────────────────────────────────┐
│                     ERROR SCENARIOS                           │
└──────────────────────────────────────────────────────────────┘

SCENARIO 1: Invalid Token
   User Request
        │
        ▼
   API Gateway
        │
        ├─ Cognito Authorizer
        │   └─ Token expired ✗
        │
        └─ Return 401 Unauthorized
                │
                ▼
   React App shows error
   "Session expired. Please login again."

SCENARIO 2: Lambda Timeout
   API Gateway invokes Lambda
        │
        ▼
   Lambda starts processing
        │
        ├─ DynamoDB query takes 35s
        │   (Timeout is 30s)
        │
        └─ Lambda times out ✗
                │
                ▼
   API Gateway returns 504 Gateway Timeout
                │
                ▼
   React App shows error
   "Request timed out. Please try again."

SCENARIO 3: DynamoDB Throttling
   Lambda → DynamoDB
        │
        ▼
   DynamoDB
        │
        ├─ Too many requests
        │   (Exceeded capacity)
        │
        └─ Return 400 ProvisionedThroughputExceededException
                │
                ▼
   Lambda catches error
        │
        └─ Retry with exponential backoff
                │
                ├─ Success on retry 2 ✓
                │
                └─ Return 200 OK

SCENARIO 4: S3 Upload Failure
   Polly Lambda → S3
        │
        ▼
   S3 putObject fails
        │
        ├─ Network error
        │
        └─ Lambda catches error
                │
                ├─ Log to CloudWatch
                │
                └─ Return 500 Internal Server Error
                        │
                        ▼
   React App shows error
   "Failed to generate audio. Please try again."

SCENARIO 5: WAF Blocks Request
   User Request
        │
        ▼
   CloudFront → WAF
        │
        ├─ Rate limit exceeded
        │   (> 2000 requests in 5 min)
        │
        └─ Return 403 Forbidden
                │
                ▼
   React App shows error
   "Too many requests. Please wait."
```

---

## 8. Monitoring & Logging Flow

```
┌──────────────────────────────────────────────────────────────┐
│                  CLOUDWATCH INTEGRATION                       │
└──────────────────────────────────────────────────────────────┘

Every Lambda Execution
        │
        ├─ START RequestId: abc-123
        │
        ├─ Log: "Processing POST /notes"
        │
        ├─ Log: "User: user-xyz"
        │
        ├─ Log: "DynamoDB PutItem success"
        │
        ├─ END RequestId: abc-123
        │
        └─ REPORT RequestId: abc-123
            Duration: 245.67 ms
            Billed Duration: 246 ms
            Memory Size: 512 MB
            Max Memory Used: 87 MB

CloudWatch Log Groups
├── /aws/lambda/TodoNotes-CRUD
│   └── Streams by date
│       └── 2024/02/28
│           └── [$LATEST]abc123...
│
├── /aws/lambda/TodoNotes-Polly
│   └── Streams by date
│
└── /aws/apigateway/TodoNotes-API
    └── Access logs
        └── IP, Method, Path, Status, Latency

CloudWatch Metrics (Automatic)
├── Lambda
│   ├── Invocations (count)
│   ├── Duration (ms)
│   ├── Errors (count)
│   ├── Throttles (count)
│   └── ConcurrentExecutions (count)
│
├── API Gateway
│   ├── Count (requests)
│   ├── 4XXError (count)
│   ├── 5XXError (count)
│   └── Latency (ms)
│
├── DynamoDB
│   ├── ConsumedReadCapacityUnits
│   ├── ConsumedWriteCapacityUnits
│   ├── UserErrors (count)
│   └── SystemErrors (count)
│
└── CloudFront
    ├── Requests (count)
    ├── BytesDownloaded
    ├── 4xxErrorRate (%)
    └── 5xxErrorRate (%)

Alarms (Optional)
├── Lambda Errors > 10 in 5 minutes
│   └── SNS → Email notification
│
├── API Gateway 5XX > 5% in 5 minutes
│   └── SNS → Email notification
│
└── DynamoDB Throttles > 0
    └── SNS → Email notification
```

---

**Use these diagrams to understand:**
- How services connect
- Where data flows
- What happens when errors occur
- How to debug issues
- Where to optimize performance
