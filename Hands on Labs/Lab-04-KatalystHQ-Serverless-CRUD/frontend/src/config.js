// AWS Configuration - Update after CDK deployment
// Run: cd cdk && cdk deploy
// Copy outputs to this file
export const awsConfig = {
  region: 'us-east-1', // Your AWS region
  userPoolId: 'YOUR_USER_POOL_ID', // From CDK output: UserPoolId
  userPoolClientId: 'YOUR_USER_POOL_CLIENT_ID', // From CDK output: UserPoolClientId
  identityPoolId: 'YOUR_IDENTITY_POOL_ID', // From CDK output: IdentityPoolId
  apiEndpoint: 'YOUR_API_ENDPOINT', // From CDK output: ApiEndpoint (must end with /)
  audioBucket: 'YOUR_AUDIO_BUCKET_NAME', // From CDK output: AudioBucketName
};
