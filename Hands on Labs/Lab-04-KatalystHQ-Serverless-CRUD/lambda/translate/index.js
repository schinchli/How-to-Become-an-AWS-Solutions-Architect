const { TranslateClient, TranslateTextCommand } = require('@aws-sdk/client-translate');

const translate = new TranslateClient({});

exports.handler = async (event) => {
  console.log('Event:', JSON.stringify(event, null, 2));

  try {
    const body = JSON.parse(event.body);
    const { text, targetLanguage, sourceLanguage = 'auto' } = body;

    if (!text || !targetLanguage) {
      return response(400, { error: 'Text and targetLanguage are required' });
    }

    const params = {
      Text: text,
      SourceLanguageCode: sourceLanguage,
      TargetLanguageCode: targetLanguage,
    };

    const command = new TranslateTextCommand(params);
    const result = await translate.send(command);

    return response(200, {
      originalText: text,
      translatedText: result.TranslatedText,
      sourceLanguage: result.SourceLanguageCode,
      targetLanguage: result.TargetLanguageCode,
    });
  } catch (error) {
    console.error('Error:', error);
    return response(500, { error: error.message });
  }
};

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
