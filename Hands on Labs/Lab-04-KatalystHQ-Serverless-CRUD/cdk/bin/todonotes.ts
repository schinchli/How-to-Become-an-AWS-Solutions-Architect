#!/usr/bin/env node
import 'source-map-support/register';
import * as cdk from 'aws-cdk-lib';
import { TodoNotesStack } from '../lib/todonotes-stack';

const app = new cdk.App();

new TodoNotesStack(app, 'TodoNotesStack', {
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION || 'us-east-1',
  },
  description: 'Serverless To-Do Notes Application with Cognito, S3, CloudFront, WAF, Polly, and Translate',
});

app.synth();
