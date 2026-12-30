# Serverless Notes App: Architecture on AWS

## System Architecture

### Overview
The To-Do Notes application is a fully serverless, event-driven system built on AWS using modern cloud-native patterns.

### Architecture Layers

#### 1. Presentation Layer
- **CloudFront**: Global CDN for low-latency content delivery
- **WAF**: Web Application Firewall protecting against common attacks
- **S3 Static Website**: React SPA hosted on S3
- **OAC**: Origin Access Control preventing direct S3 access

#### 2. Authentication Layer
- **Cognito User Pool**: User authentication and management
- **Cognito Identity Pool**: AWS credentials for authenticated users
- **JWT Tokens**: Secure API authorization

#### 3. API Layer
- **API Gateway**: RESTful API with Cognito authorizer
- **Lambda Functions**: Serverless compute for business logic
  - CRUD Lambda: Note operations
  - Polly Lambda: Text-to-speech conversion
  - Translate Lambda: Multi-language translation

#### 4. Data Layer
- **DynamoDB**: NoSQL database for notes
  - Partition Key: userId
  - Sort Key: noteId
  - GSI: TimestampIndex for chronological queries
- **S3 Audio Bucket**: Storage for generated audio files

#### 5. Security Layer
- **WAF Rules**:
  - Rate limiting (2000 requests/5 minutes)
  - AWS Managed Rules (OWASP Top 10)
  - SQL injection protection
- **IAM Roles**: Least privilege access for Lambda functions
- **Encryption**: At-rest and in-transit encryption

### API Endpoints

```
GET    /notes              - List all notes for user
POST   /notes              - Create new note
GET    /notes/{id}         - Get specific note
PUT    /notes/{id}         - Update note
DELETE /notes/{id}         - Delete note
POST   /notes/{id}/audio   - Generate audio from note
POST   /notes/{id}/translate - Translate note
```

### Data Flow

#### Creating a Note
1. User submits note via React UI
2. Cognito provides JWT token
3. API Gateway validates token
4. Lambda function processes request
5. DynamoDB stores note
6. Response returned to user

#### Text-to-Speech
1. User clicks audio button
2. API Gateway routes to Polly Lambda
3. Lambda calls Amazon Polly
4. Audio stream converted to buffer
5. Uploaded to S3 audio bucket
6. Pre-signed URL returned to user
7. Audio player loads and plays file

#### Translation
1. User selects target language
2. API Gateway routes to Translate Lambda
3. Lambda calls Amazon Translate
4. Translated text returned
5. UI displays both original and translated text

### Event-Driven Architecture

The application uses event-driven patterns:
- DynamoDB Streams capture table changes
- EventBridge can trigger workflows
- SNS for notifications (future enhancement)

### Security Best Practices

1. **Network Security**
   - Private S3 buckets with OAC
   - CloudFront HTTPS only
   - WAF protection

2. **Authentication**
   - Cognito User Pool with strong password policy
   - JWT token validation on all API calls
   - Identity Pool for AWS service access

3. **Authorization**
   - User-scoped data access (userId partition key)
   - IAM roles with least privilege
   - API Gateway authorizer

4. **Data Protection**
   - S3 encryption at rest
   - DynamoDB encryption
   - HTTPS in transit

### Scalability

- **Auto-scaling**: Lambda and DynamoDB scale automatically
- **Global Distribution**: CloudFront edge locations worldwide
- **Serverless**: No server management required
- **Pay-per-use**: Cost scales with usage

### Cost Optimization

- **On-demand pricing**: DynamoDB and Lambda
- **S3 lifecycle policies**: Archive old audio files
- **CloudFront caching**: Reduce origin requests
- **Lambda memory optimization**: Right-sized functions

### Monitoring & Observability

- **CloudWatch Logs**: Lambda execution logs
- **CloudWatch Metrics**: API Gateway, Lambda, DynamoDB metrics
- **X-Ray**: Distributed tracing (can be enabled)
- **WAF Metrics**: Security event monitoring

### Disaster Recovery

- **DynamoDB Point-in-Time Recovery**: Enabled
- **S3 Versioning**: Can be enabled for buckets
- **Multi-region**: Can deploy to multiple regions
- **Backup Strategy**: DynamoDB on-demand backups

### Future Enhancements

1. **Real-time Collaboration**: WebSocket API with AppSync
2. **File Attachments**: S3 pre-signed URLs for uploads
3. **Search**: OpenSearch for full-text search
4. **Notifications**: SNS/SES for email notifications
5. **Analytics**: Kinesis for usage analytics
6. **Mobile App**: React Native with same backend
7. **Offline Support**: Service workers and local storage
8. **Voice Input**: Amazon Transcribe integration

### Technology Stack

**Frontend:**
- React 18
- Vite
- AWS Amplify
- Axios

**Backend:**
- AWS CDK (TypeScript)
- Node.js 22
- AWS SDK v3

**AWS Services:**
- S3, CloudFront, WAF
- Cognito, API Gateway
- Lambda, DynamoDB
- Polly, Translate

### Deployment

The application uses Infrastructure as Code (CDK) for:
- Reproducible deployments
- Version control
- Multi-environment support
- Automated rollbacks

### Compliance

- **GDPR**: User data isolation, deletion capability
- **HIPAA**: Can be enabled with BAA
- **SOC 2**: AWS services are SOC 2 compliant
- **PCI DSS**: No credit card data stored
