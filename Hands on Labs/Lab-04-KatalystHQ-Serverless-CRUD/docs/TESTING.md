# How to Test a Serverless App on AWS

## Testing Strategy

This application uses a multi-layered testing approach:

1. **Unit Tests**: Individual Lambda functions
2. **Integration Tests**: API endpoints with AWS services
3. **End-to-End Tests**: Full user workflows
4. **Security Tests**: WAF rules and authentication
5. **Performance Tests**: Load testing and optimization

## Unit Testing

### Lambda Functions

#### CRUD Lambda Tests

Create `lambda/crud/test.js`:

```javascript
const { handler } = require('./index');

// Mock DynamoDB
jest.mock('@aws-sdk/lib-dynamodb');

describe('CRUD Lambda', () => {
  test('List notes returns empty array for new user', async () => {
    const event = {
      httpMethod: 'GET',
      path: '/notes',
      requestContext: {
        authorizer: { claims: { sub: 'test-user' } }
      }
    };
    
    const response = await handler(event);
    expect(response.statusCode).toBe(200);
    expect(JSON.parse(response.body).notes).toEqual([]);
  });

  test('Create note returns 201', async () => {
    const event = {
      httpMethod: 'POST',
      path: '/notes',
      body: JSON.stringify({
        title: 'Test Note',
        content: 'Test Content'
      }),
      requestContext: {
        authorizer: { claims: { sub: 'test-user' } }
      }
    };
    
    const response = await handler(event);
    expect(response.statusCode).toBe(201);
  });
});
```

Run tests:
```bash
cd lambda/crud
npm install --save-dev jest
npm test
```

#### Polly Lambda Tests

Create `lambda/polly/test.js`:

```javascript
const { handler } = require('./index');

describe('Polly Lambda', () => {
  test('Generate audio with valid text', async () => {
    const event = {
      body: JSON.stringify({
        text: 'Hello world',
        voiceId: 'Joanna'
      })
    };
    
    const response = await handler(event);
    expect(response.statusCode).toBe(200);
    expect(JSON.parse(response.body)).toHaveProperty('audioUrl');
  });

  test('Reject empty text', async () => {
    const event = {
      body: JSON.stringify({ text: '' })
    };
    
    const response = await handler(event);
    expect(response.statusCode).toBe(400);
  });
});
```

#### Translate Lambda Tests

Create `lambda/translate/test.js`:

```javascript
const { handler } = require('./index');

describe('Translate Lambda', () => {
  test('Translate English to French', async () => {
    const event = {
      body: JSON.stringify({
        text: 'Hello',
        targetLanguage: 'fr'
      })
    };
    
    const response = await handler(event);
    expect(response.statusCode).toBe(200);
    const body = JSON.parse(response.body);
    expect(body.translatedText).toBeTruthy();
  });
});
```

## Integration Testing

### API Gateway Tests

Create `tests/integration/api.test.js`:

```javascript
const axios = require('axios');
const { CognitoIdentityProviderClient, InitiateAuthCommand } = require('@aws-sdk/client-cognito-identity-provider');

const API_ENDPOINT = process.env.API_ENDPOINT;
const USER_POOL_CLIENT_ID = process.env.USER_POOL_CLIENT_ID;

let authToken;

beforeAll(async () => {
  // Authenticate test user
  const client = new CognitoIdentityProviderClient({});
  const command = new InitiateAuthCommand({
    AuthFlow: 'USER_PASSWORD_AUTH',
    ClientId: USER_POOL_CLIENT_ID,
    AuthParameters: {
      USERNAME: 'test@example.com',
      PASSWORD: 'TestPassword123!'
    }
  });
  
  const response = await client.send(command);
  authToken = response.AuthenticationResult.IdToken;
});

describe('Notes API', () => {
  let noteId;

  test('Create note', async () => {
    const response = await axios.post(
      `${API_ENDPOINT}notes`,
      {
        title: 'Integration Test Note',
        content: 'This is a test'
      },
      {
        headers: { Authorization: `Bearer ${authToken}` }
      }
    );
    
    expect(response.status).toBe(201);
    expect(response.data).toHaveProperty('noteId');
    noteId = response.data.noteId;
  });

  test('List notes', async () => {
    const response = await axios.get(
      `${API_ENDPOINT}notes`,
      {
        headers: { Authorization: `Bearer ${authToken}` }
      }
    );
    
    expect(response.status).toBe(200);
    expect(response.data.notes).toBeInstanceOf(Array);
  });

  test('Get note by ID', async () => {
    const response = await axios.get(
      `${API_ENDPOINT}notes/${noteId}`,
      {
        headers: { Authorization: `Bearer ${authToken}` }
      }
    );
    
    expect(response.status).toBe(200);
    expect(response.data.noteId).toBe(noteId);
  });

  test('Update note', async () => {
    const response = await axios.put(
      `${API_ENDPOINT}notes/${noteId}`,
      {
        title: 'Updated Title',
        content: 'Updated Content'
      },
      {
        headers: { Authorization: `Bearer ${authToken}` }
      }
    );
    
    expect(response.status).toBe(200);
    expect(response.data.title).toBe('Updated Title');
  });

  test('Generate audio', async () => {
    const response = await axios.post(
      `${API_ENDPOINT}notes/${noteId}/audio`,
      {
        text: 'Hello world',
        voiceId: 'Joanna'
      },
      {
        headers: { Authorization: `Bearer ${authToken}` }
      }
    );
    
    expect(response.status).toBe(200);
    expect(response.data).toHaveProperty('audioUrl');
  });

  test('Translate note', async () => {
    const response = await axios.post(
      `${API_ENDPOINT}notes/${noteId}/translate`,
      {
        text: 'Hello',
        targetLanguage: 'fr'
      },
      {
        headers: { Authorization: `Bearer ${authToken}` }
      }
    );
    
    expect(response.status).toBe(200);
    expect(response.data.translatedText).toBeTruthy();
  });

  test('Delete note', async () => {
    const response = await axios.delete(
      `${API_ENDPOINT}notes/${noteId}`,
      {
        headers: { Authorization: `Bearer ${authToken}` }
      }
    );
    
    expect(response.status).toBe(200);
  });
});

describe('Authentication', () => {
  test('Reject unauthenticated request', async () => {
    try {
      await axios.get(`${API_ENDPOINT}notes`);
      fail('Should have thrown error');
    } catch (error) {
      expect(error.response.status).toBe(401);
    }
  });

  test('Reject invalid token', async () => {
    try {
      await axios.get(
        `${API_ENDPOINT}notes`,
        {
          headers: { Authorization: 'Bearer invalid-token' }
        }
      );
      fail('Should have thrown error');
    } catch (error) {
      expect(error.response.status).toBe(401);
    }
  });
});
```

Run integration tests:
```bash
npm install --save-dev jest axios
export API_ENDPOINT="https://your-api.execute-api.us-east-1.amazonaws.com/prod/"
export USER_POOL_CLIENT_ID="your-client-id"
npm test
```

## End-to-End Testing

### Playwright Tests

Create `tests/e2e/app.spec.js`:

```javascript
const { test, expect } = require('@playwright/test');

const APP_URL = process.env.APP_URL || 'https://your-cloudfront-url.cloudfront.net';

test.describe('To-Do Notes Application', () => {
  test('Sign up and create note', async ({ page }) => {
    await page.goto(APP_URL);
    
    // Sign up
    await page.click('text=Create Account');
    await page.fill('input[name="email"]', `test${Date.now()}@example.com`);
    await page.fill('input[name="password"]', 'TestPassword123!');
    await page.click('button[type="submit"]');
    
    // Wait for verification (manual step in real scenario)
    // For testing, use pre-verified account
    
    // Create note
    await page.fill('input[placeholder*="title"]', 'E2E Test Note');
    await page.fill('textarea[placeholder*="content"]', 'This is an E2E test');
    await page.click('button:has-text("Add Note")');
    
    // Verify note appears
    await expect(page.locator('text=E2E Test Note')).toBeVisible();
  });

  test('Generate audio for note', async ({ page }) => {
    // Assume logged in
    await page.goto(APP_URL);
    
    // Click audio button
    await page.click('button:has-text("🔊")');
    
    // Wait for audio element
    await expect(page.locator('audio')).toBeVisible({ timeout: 10000 });
  });

  test('Translate note', async ({ page }) => {
    await page.goto(APP_URL);
    
    // Click translate button
    await page.click('button:has-text("🌐")');
    
    // Select language
    await page.selectOption('select', 'fr');
    await page.click('button:has-text("Translate")');
    
    // Verify translation appears
    await expect(page.locator('.translated-text')).toBeVisible({ timeout: 5000 });
  });

  test('Edit and delete note', async ({ page }) => {
    await page.goto(APP_URL);
    
    // Edit note
    await page.click('button:has-text("Edit")');
    await page.fill('input[type="text"]', 'Edited Title');
    await page.click('button:has-text("Save")');
    
    // Verify edit
    await expect(page.locator('text=Edited Title')).toBeVisible();
    
    // Delete note
    page.on('dialog', dialog => dialog.accept());
    await page.click('button:has-text("Delete")');
    
    // Verify deletion
    await expect(page.locator('text=Edited Title')).not.toBeVisible();
  });
});
```

Run E2E tests:
```bash
npm install --save-dev @playwright/test
npx playwright install
npx playwright test
```

## Security Testing

### WAF Testing

Test rate limiting:
```bash
# Send 2100 requests in 5 minutes (should trigger WAF)
for i in {1..2100}; do
  curl -s https://your-cloudfront-url.cloudfront.net/ > /dev/null
  echo "Request $i"
done
```

Test SQL injection protection:
```bash
curl -X POST https://your-api.execute-api.us-east-1.amazonaws.com/prod/notes \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Test","content":"'; DROP TABLE notes;--"}'
```

### Authentication Testing

Test unauthorized access:
```bash
# Should return 401
curl https://your-api.execute-api.us-east-1.amazonaws.com/prod/notes
```

Test expired token:
```bash
# Should return 401
curl -H "Authorization: Bearer expired-token" \
  https://your-api.execute-api.us-east-1.amazonaws.com/prod/notes
```

## Performance Testing

### Load Testing with Artillery

Create `tests/load/artillery.yml`:

```yaml
config:
  target: "https://your-api.execute-api.us-east-1.amazonaws.com/prod"
  phases:
    - duration: 60
      arrivalRate: 10
      name: "Warm up"
    - duration: 120
      arrivalRate: 50
      name: "Sustained load"
    - duration: 60
      arrivalRate: 100
      name: "Peak load"
  variables:
    token: "YOUR_JWT_TOKEN"

scenarios:
  - name: "List and create notes"
    flow:
      - get:
          url: "/notes"
          headers:
            Authorization: "Bearer {{ token }}"
      - post:
          url: "/notes"
          headers:
            Authorization: "Bearer {{ token }}"
          json:
            title: "Load Test Note"
            content: "This is a load test"
```

Run load test:
```bash
npm install -g artillery
artillery run tests/load/artillery.yml
```

### Lambda Performance

Monitor Lambda metrics:
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/Lambda \
  --metric-name Duration \
  --dimensions Name=FunctionName,Value=TodoNotes-CRUD \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 3600 \
  --statistics Average,Maximum
```

## Manual Testing Checklist

### Functional Testing

- [ ] User can sign up with email
- [ ] User receives verification email
- [ ] User can sign in
- [ ] User can create note
- [ ] User can view all notes
- [ ] User can edit note
- [ ] User can delete note
- [ ] User can generate audio
- [ ] Audio plays correctly
- [ ] User can translate note
- [ ] Translation displays correctly
- [ ] User can sign out

### UI/UX Testing

- [ ] Responsive design on mobile
- [ ] Responsive design on tablet
- [ ] Responsive design on desktop
- [ ] Loading states display
- [ ] Error messages display
- [ ] Success messages display
- [ ] Buttons are clickable
- [ ] Forms validate input
- [ ] Modal opens and closes
- [ ] Audio player controls work

### Security Checklist

- [ ] Unauthenticated users redirected to login
- [ ] Users can only see their own notes
- [ ] XSS protection works
- [ ] CSRF protection works
- [ ] SQL injection blocked
- [ ] Rate limiting works
- [ ] HTTPS enforced

### Performance Checklist

- [ ] Page loads in < 3 seconds
- [ ] API responses in < 1 second
- [ ] Audio generation in < 5 seconds
- [ ] Translation in < 2 seconds
- [ ] No memory leaks
- [ ] Handles 100 concurrent users

## Continuous Testing

### GitHub Actions

Create `.github/workflows/test.yml`:

```yaml
name: Test

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: actions/setup-node@v2
        with:
          node-version: '18'
      
      - name: Install dependencies
        run: |
          cd lambda/crud && npm install
          cd ../polly && npm install
          cd ../translate && npm install
      
      - name: Run unit tests
        run: |
          cd lambda/crud && npm test
          cd ../polly && npm test
          cd ../translate && npm test
      
      - name: Run integration tests
        env:
          API_ENDPOINT: ${{ secrets.API_ENDPOINT }}
          USER_POOL_CLIENT_ID: ${{ secrets.USER_POOL_CLIENT_ID }}
        run: npm test
```

## Test Coverage

Generate coverage report:
```bash
npm test -- --coverage
```

Target coverage:
- Unit tests: > 80%
- Integration tests: > 70%
- E2E tests: Critical paths covered

## Debugging Tests

### CloudWatch Logs

```bash
# Tail Lambda logs
aws logs tail /aws/lambda/TodoNotes-CRUD --follow

# Filter errors
aws logs filter-pattern /aws/lambda/TodoNotes-CRUD --filter-pattern "ERROR"
```

### X-Ray Tracing

Enable X-Ray in Lambda:
```typescript
const lambda = new lambda.Function(this, 'CrudLambda', {
  tracing: lambda.Tracing.ACTIVE,
  // ... other config
});
```

View traces in AWS Console.

## Best Practices

1. **Test Early**: Write tests before code (TDD)
2. **Test Often**: Run tests on every commit
3. **Test Realistically**: Use production-like data
4. **Test Automatically**: CI/CD pipeline
5. **Test Comprehensively**: Unit + Integration + E2E
6. **Monitor Production**: Real user monitoring
7. **Fix Quickly**: Address failures immediately

---

**Happy Testing! 🧪**
