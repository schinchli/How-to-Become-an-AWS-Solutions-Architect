# Serverless Notes App: REST API Reference (API Gateway and Lambda)

## Base URL

```
https://YOUR-API-ID.execute-api.REGION.amazonaws.com/prod/
```

## Authentication

All endpoints require authentication via AWS Cognito JWT token.

**Header:**
```
Authorization: Bearer <JWT_TOKEN>
```

## Endpoints

### 1. List Notes

Get all notes for the authenticated user.

**Request:**
```http
GET /notes
```

**Response:**
```json
{
  "notes": [
    {
      "userId": "user-123",
      "noteId": "note-456",
      "title": "My First Note",
      "content": "This is the content",
      "createdAt": "2024-01-15T10:30:00Z",
      "updatedAt": "2024-01-15T10:30:00Z"
    }
  ]
}
```

### 2. Get Note

Get a specific note by ID.

**Request:**
```http
GET /notes/{noteId}
```

**Response:**
```json
{
  "userId": "user-123",
  "noteId": "note-456",
  "title": "My First Note",
  "content": "This is the content",
  "createdAt": "2024-01-15T10:30:00Z",
  "updatedAt": "2024-01-15T10:30:00Z"
}
```

**Error Response (404):**
```json
{
  "error": "Note not found"
}
```

### 3. Create Note

Create a new note.

**Request:**
```http
POST /notes
Content-Type: application/json

{
  "title": "My New Note",
  "content": "This is the content of my note"
}
```

**Response (201):**
```json
{
  "userId": "user-123",
  "noteId": "note-789",
  "title": "My New Note",
  "content": "This is the content of my note",
  "createdAt": "2024-01-15T11:00:00Z",
  "updatedAt": "2024-01-15T11:00:00Z"
}
```

### 4. Update Note

Update an existing note.

**Request:**
```http
PUT /notes/{noteId}
Content-Type: application/json

{
  "title": "Updated Title",
  "content": "Updated content"
}
```

**Response:**
```json
{
  "userId": "user-123",
  "noteId": "note-456",
  "title": "Updated Title",
  "content": "Updated content",
  "createdAt": "2024-01-15T10:30:00Z",
  "updatedAt": "2024-01-15T11:30:00Z"
}
```

### 5. Delete Note

Delete a note.

**Request:**
```http
DELETE /notes/{noteId}
```

**Response:**
```json
{
  "message": "Note deleted successfully"
}
```

### 6. Generate Audio

Convert note text to speech using Amazon Polly.

**Request:**
```http
POST /notes/{noteId}/audio
Content-Type: application/json

{
  "text": "This is the text to convert to speech",
  "voiceId": "Joanna",
  "languageCode": "en-US"
}
```

**Parameters:**
- `text` (required): Text to convert to speech
- `voiceId` (optional): Polly voice ID (default: "Joanna")
- `languageCode` (optional): Language code (default: "en-US")

**Available Voices:**
- English (US): Joanna, Matthew, Ivy, Justin, Kendra, Kimberly, Salli, Joey
- English (UK): Amy, Emma, Brian
- French: Celine, Lea, Mathieu
- Spanish: Conchita, Lucia, Enrique, Miguel
- German: Marlene, Vicki, Hans
- Italian: Carla, Bianca, Giorgio
- Portuguese: Ines, Cristiano
- Japanese: Mizuki, Takumi

**Response:**
```json
{
  "audioUrl": "https://bucket.s3.amazonaws.com/audio/uuid.mp3",
  "audioKey": "audio/uuid.mp3",
  "voiceId": "Joanna",
  "languageCode": "en-US"
}
```

### 7. Translate Note

Translate note text to another language.

**Request:**
```http
POST /notes/{noteId}/translate
Content-Type: application/json

{
  "text": "Hello, how are you?",
  "targetLanguage": "fr",
  "sourceLanguage": "auto"
}
```

**Parameters:**
- `text` (required): Text to translate
- `targetLanguage` (required): Target language code
- `sourceLanguage` (optional): Source language code (default: "auto")

**Supported Languages:**
- `en` - English
- `fr` - French
- `es` - Spanish
- `de` - German
- `it` - Italian
- `pt` - Portuguese
- `ja` - Japanese
- `zh` - Chinese (Simplified)
- `ar` - Arabic
- `ru` - Russian
- And 70+ more languages

**Response:**
```json
{
  "originalText": "Hello, how are you?",
  "translatedText": "Bonjour, comment allez-vous?",
  "sourceLanguage": "en",
  "targetLanguage": "fr"
}
```

## Error Responses

### 400 Bad Request
```json
{
  "error": "Text and targetLanguage are required"
}
```

### 401 Unauthorized
```json
{
  "message": "Unauthorized"
}
```

### 404 Not Found
```json
{
  "error": "Note not found"
}
```

### 500 Internal Server Error
```json
{
  "error": "Internal server error message"
}
```

## Rate Limits

- WAF rate limit: 2000 requests per 5 minutes per IP
- API Gateway throttle: 10,000 requests per second (default)
- Lambda concurrent executions: 1000 (default)

## CORS

All endpoints support CORS with:
- Allowed Origins: `*`
- Allowed Methods: `GET, POST, PUT, DELETE, OPTIONS`
- Allowed Headers: `Content-Type, Authorization`

## Example Usage

### JavaScript (Axios)

```javascript
import axios from 'axios';

const API_ENDPOINT = 'https://api-id.execute-api.us-east-1.amazonaws.com/prod/';
const token = 'YOUR_JWT_TOKEN';

// List notes
const notes = await axios.get(`${API_ENDPOINT}notes`, {
  headers: { Authorization: `Bearer ${token}` }
});

// Create note
const newNote = await axios.post(`${API_ENDPOINT}notes`, {
  title: 'My Note',
  content: 'Note content'
}, {
  headers: { Authorization: `Bearer ${token}` }
});

// Generate audio
const audio = await axios.post(`${API_ENDPOINT}notes/${noteId}/audio`, {
  text: 'Hello world',
  voiceId: 'Joanna'
}, {
  headers: { Authorization: `Bearer ${token}` }
});

// Translate
const translation = await axios.post(`${API_ENDPOINT}notes/${noteId}/translate`, {
  text: 'Hello',
  targetLanguage: 'fr'
}, {
  headers: { Authorization: `Bearer ${token}` }
});
```

### cURL

```bash
# List notes
curl -H "Authorization: Bearer $TOKEN" \
  https://api-id.execute-api.us-east-1.amazonaws.com/prod/notes

# Create note
curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"My Note","content":"Content"}' \
  https://api-id.execute-api.us-east-1.amazonaws.com/prod/notes

# Generate audio
curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello","voiceId":"Joanna"}' \
  https://api-id.execute-api.us-east-1.amazonaws.com/prod/notes/NOTE_ID/audio

# Translate
curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello","targetLanguage":"fr"}' \
  https://api-id.execute-api.us-east-1.amazonaws.com/prod/notes/NOTE_ID/translate
```

## Data Models

### Note

```typescript
interface Note {
  userId: string;      // Cognito user ID (partition key)
  noteId: string;      // UUID (sort key)
  title: string;       // Note title
  content: string;     // Note content
  createdAt: string;   // ISO 8601 timestamp
  updatedAt: string;   // ISO 8601 timestamp
}
```

### DynamoDB Schema

**Table Name:** `TodoNotes`

**Keys:**
- Partition Key: `userId` (String)
- Sort Key: `noteId` (String)

**Global Secondary Index:**
- Index Name: `TimestampIndex`
- Partition Key: `userId` (String)
- Sort Key: `createdAt` (String)

## Best Practices

1. **Token Management**: Store JWT tokens securely, refresh before expiration
2. **Error Handling**: Always handle API errors gracefully
3. **Retry Logic**: Implement exponential backoff for failed requests
4. **Caching**: Cache note list to reduce API calls
5. **Pagination**: Implement pagination for large note lists (future enhancement)
6. **Validation**: Validate input on client side before API calls
7. **Audio Caching**: Cache generated audio URLs to avoid regeneration
8. **Translation Caching**: Cache translations to reduce costs

## Limitations

- Maximum note size: 400 KB (DynamoDB item limit)
- Maximum audio text: 3000 characters (Polly limit)
- Maximum translation text: 5000 bytes (Translate limit)
- Audio format: MP3 only
- Audio quality: Standard (neural voices available)

## Future Enhancements

- Pagination for note lists
- Search and filtering
- Note sharing
- Collaborative editing
- File attachments
- Rich text formatting
- Note categories/tags
- Batch operations
- WebSocket for real-time updates
