const { DynamoDBClient } = require('@aws-sdk/client-dynamodb');
const { DynamoDBDocumentClient, PutCommand, GetCommand, QueryCommand, UpdateCommand, DeleteCommand } = require('@aws-sdk/lib-dynamodb');
const { randomUUID } = require('crypto'); // built in: no packages to install or bundle

const client = new DynamoDBClient({});
const ddb = DynamoDBDocumentClient.from(client);
const TABLE_NAME = process.env.TABLE_NAME;

exports.handler = async (event) => {
  console.log('Event:', JSON.stringify(event, null, 2));

  const userId = event.requestContext.authorizer.claims.sub;
  const httpMethod = event.httpMethod;
  const path = event.path;

  try {
    switch (httpMethod) {
      case 'GET':
        if (event.pathParameters?.id) {
          return await getNote(userId, event.pathParameters.id);
        }
        return await listNotes(userId);

      case 'POST':
        return await createNote(userId, JSON.parse(event.body));

      case 'PUT':
        return await updateNote(userId, event.pathParameters.id, JSON.parse(event.body));

      case 'DELETE':
        return await deleteNote(userId, event.pathParameters.id);

      default:
        return response(405, { error: 'Method not allowed' });
    }
  } catch (error) {
    console.error('Error:', error);
    return response(500, { error: error.message });
  }
};

async function listNotes(userId) {
  const params = {
    TableName: TABLE_NAME,
    KeyConditionExpression: 'userId = :userId',
    ExpressionAttributeValues: { ':userId': userId },
    ScanIndexForward: false,
  };

  const result = await ddb.send(new QueryCommand(params));
  return response(200, { notes: result.Items || [] });
}

async function getNote(userId, noteId) {
  const params = {
    TableName: TABLE_NAME,
    Key: { userId, noteId },
  };

  const result = await ddb.send(new GetCommand(params));
  if (!result.Item) {
    return response(404, { error: 'Note not found' });
  }
  return response(200, result.Item);
}

async function createNote(userId, body) {
  const noteId = randomUUID();
  const timestamp = new Date().toISOString();

  const note = {
    userId,
    noteId,
    title: body.title,
    content: body.content,
    createdAt: timestamp,
    updatedAt: timestamp,
  };

  await ddb.send(new PutCommand({
    TableName: TABLE_NAME,
    Item: note,
  }));

  return response(201, note);
}

async function updateNote(userId, noteId, body) {
  const timestamp = new Date().toISOString();

  const params = {
    TableName: TABLE_NAME,
    Key: { userId, noteId },
    UpdateExpression: 'SET title = :title, content = :content, updatedAt = :updatedAt',
    ExpressionAttributeValues: {
      ':title': body.title,
      ':content': body.content,
      ':updatedAt': timestamp,
    },
    ConditionExpression: 'attribute_exists(noteId)', // without it an update of a missing note would create one
    ReturnValues: 'ALL_NEW',
  };

  try {
    const result = await ddb.send(new UpdateCommand(params));
    return response(200, result.Attributes);
  } catch (error) {
    if (error.name === 'ConditionalCheckFailedException') return response(404, { error: 'Note not found' });
    throw error;
  }
}

async function deleteNote(userId, noteId) {
  await ddb.send(new DeleteCommand({
    TableName: TABLE_NAME,
    Key: { userId, noteId },
  }));

  return response(200, { message: 'Note deleted successfully' });
}

function response(statusCode, body) {
  return {
    statusCode,
    headers: {
      'Content-Type': 'application/json',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'Content-Type,Authorization',
    },
    body: JSON.stringify(body),
  };
}
