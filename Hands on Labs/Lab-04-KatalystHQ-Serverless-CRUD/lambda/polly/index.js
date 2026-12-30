const { PollyClient, SynthesizeSpeechCommand } = require('@aws-sdk/client-polly');
const { S3Client, PutObjectCommand, GetObjectCommand } = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');
const { randomUUID } = require('crypto');

const polly = new PollyClient({});
const s3 = new S3Client({});
const AUDIO_BUCKET = process.env.AUDIO_BUCKET;

exports.handler = async (event) => {
  console.log('Event:', JSON.stringify(event, null, 2));

  try {
    const body = JSON.parse(event.body);
    const { text, voiceId = 'Joanna', languageCode = 'en-US' } = body;

    if (!text) {
      return response(400, { error: 'Text is required' });
    }

    // Synthesize speech with Polly
    const pollyParams = {
      Text: text,
      OutputFormat: 'mp3',
      VoiceId: voiceId,
      LanguageCode: languageCode,
      Engine: 'neural',
    };

    const pollyCommand = new SynthesizeSpeechCommand(pollyParams);
    const pollyResponse = await polly.send(pollyCommand);

    // Convert stream to buffer
    const audioBuffer = await streamToBuffer(pollyResponse.AudioStream);

    // Upload to S3
    const audioKey = `audio/${randomUUID()}.mp3`;
    await s3.send(new PutObjectCommand({
      Bucket: AUDIO_BUCKET,
      Key: audioKey,
      Body: audioBuffer,
      ContentType: 'audio/mpeg',
    }));

    // The bucket is private: the link works for one hour and only for this object.
    const audioUrl = await getSignedUrl(s3, new GetObjectCommand({ Bucket: AUDIO_BUCKET, Key: audioKey }), { expiresIn: 3600 });

    return response(200, {
      audioUrl,
      audioKey,
      voiceId,
      languageCode,
    });
  } catch (error) {
    console.error('Error:', error);
    return response(500, { error: error.message });
  }
};

async function streamToBuffer(stream) {
  const chunks = [];
  for await (const chunk of stream) {
    chunks.push(chunk);
  }
  return Buffer.concat(chunks);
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
