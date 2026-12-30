# Build a Serverless CRUD App on AWS: Hands-On Lab with Lambda, API Gateway, DynamoDB and Cognito

[![AWS](https://img.shields.io/badge/AWS-Serverless-FF9900?logo=amazon-aws)](https://aws.amazon.com/serverless/)
[![CDK](https://img.shields.io/badge/CDK-TypeScript-blue)](https://aws.amazon.com/cdk/)
[![React](https://img.shields.io/badge/React-18-61dafb?logo=react)](https://react.dev/)
[![Difficulty](https://img.shields.io/badge/Difficulty-Intermediate-yellow)]()
[![Duration](https://img.shields.io/badge/Duration-30%20mins-lightgrey)]()

> **Architecting on AWS** - Hands-on Lab Series
> **Level:** Intermediate | **Time:** 30 minutes | **Cost:** a few cents for an hour of testing. The web ACL is the one fixed charge (about 7 US dollars a month if left running), so delete the lab when you finish.

Deploy a complete serverless notes application (KatalystHQ) with one script: a React front end on S3 and CloudFront, sign-in with Amazon Cognito, a REST API on API Gateway, three Lambda functions, a DynamoDB table, text-to-speech with Amazon Polly and translation with Amazon Translate. Everything is defined in AWS CDK (TypeScript), and no server is yours to patch.

**What you will learn**

- How a browser, CloudFront, API Gateway, Lambda and DynamoDB fit together in a serverless web app
- How a Cognito user pool issues a token and an API Gateway authorizer checks it before your code runs
- How to model per-user data in DynamoDB with a partition key and a sort key
- How to keep both S3 buckets private: origin access control for the site, presigned links for the audio
- How AWS CDK turns about 300 lines of TypeScript into more than 60 CloudFormation resources

**Learning path: step 4 of 4** ([see the whole path](../../README.md#learning-path-watch-then-build))

| Before this lab | Watch first | After this lab |
|---|---|---|
| [Lab 3: WordPress on ECS Fargate](../Lab-03-WordPress-ECS/README.md) | [Week 5: RDS, Aurora, DynamoDB and Multi-AZ](https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA) | [Generative and agentic AI on AWS](../../Generative%20AI%20on%20AWS/README.md) |


---

## Watch the Video Series (SAA-C03 Exam Prep)

<p align="center"><a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/PjY-Js7ByrI/maxresdefault.jpg" width="320" height="360" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 5: Databases: RDS, Aurora, DynamoDB and Multi-AZ"></a><br><b>Watch before this lab: <a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA">▶ Week 5: Databases: RDS, Aurora, DynamoDB and Multi-AZ</a></b> (62 min)<br>Multi-AZ or a read replica? One survives an outage, the other scales reads.</p>

The whole series:

<table>
<tr>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/wkTnMNkhFQc/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 1: IAM and account security"><br>Week 1: IAM</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/F8ZDbHkEUS0/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 2: VPC networking: subnets, NAT and security groups"><br>Week 2: VPC</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/BxQ3jcuj8RU/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 3: Transit Gateway, Direct Connect and EC2"><br>Week 3: Hybrid and EC2</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/1BiA0fMYKN0/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 4: S3 vs EBS vs EFS storage"><br>Week 4: Storage</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/PjY-Js7ByrI/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 5: Databases: RDS, Aurora, DynamoDB and Multi-AZ"><br>Week 5: Databases</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/vgCEvdXQ4ZQ/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 6: ECS vs EKS vs Fargate and CloudFormation"><br>Week 6: Containers</a></td>
</tr>
</table>

[▶ Play the whole series on YouTube](https://www.youtube.com/playlist?list=PLMIo9wW6ySrA)

---

## Architecture

![Serverless notes app: CloudFront, Cognito, API Gateway, Lambda, DynamoDB, Polly and Translate](diagrams/architecture.svg)

Editable source: [diagrams/architecture.excalidraw](diagrams/architecture.excalidraw) (open it at [excalidraw.com](https://excalidraw.com)).

| Piece | What it does here |
|-------|-------------------|
| **CloudFront + S3** | Serves the React app over HTTPS from a private bucket. |
| **AWS WAF** | Blocks an IP address that sends more than 2,000 requests in five minutes, and applies the AWS common rule set. |
| **Cognito user pool** | Sign-up with email verification, sign-in, and the ID token the browser sends with every API call. |
| **API Gateway** | One REST API. A Cognito authorizer rejects any call without a valid token (401) before Lambda is invoked. |
| **Lambda: CRUD** | Create, list, read, update and delete notes. The user ID comes from the token, never from the request body. |
| **Lambda: speech** | Sends the note text to Polly, stores the MP3 in a private bucket and returns a link that works for one hour. |
| **Lambda: translate** | Translates the note text with Amazon Translate. |
| **DynamoDB** | Table `TodoNotes`: partition key `userId`, sort key `noteId`, on-demand billing. |

---

## Do the Lab (30 minutes)

You need Node.js 20 or newer, the AWS CLI (v2) and `jq`, signed in to an account where you may create the resources above. Deploy in **us-east-1**: a web ACL for CloudFront can only be created there, and the script stops if you are elsewhere.

### 1. Deploy

```bash
./deploy.sh
```

The script installs the CDK project, bootstraps CDK in the account if needed, deploys the stack, writes the stack outputs into `frontend/src/config.js`, builds the React app and uploads it. It takes about eight minutes, most of it CloudFront. The last line printed is the address of the app.

### 2. Check it

Open the address. You get the Cognito sign-in form:

![The sign-in and create-account form](screenshots/01-sign-in.png)

Choose **Create Account**, enter an email address you can read, and type the code Cognito emails you. Then add a note or two:

![The notes app with two notes](screenshots/02-notes-app.png)

Press the speaker button on a note to hear it. In the console, **CloudFormation → Stacks → TodoNotesStack → Resources** shows everything the CDK code created:

![The stack's resources in the CloudFormation console](screenshots/03-cloudformation-resources.jpg)

Now test the API from a terminal. First prove that it refuses a caller with no token:

```bash
API=$(jq -r .TodoNotesStack.ApiEndpoint outputs.json)
curl -s -o /dev/null -w "%{http_code}\n" ${API}notes          # 401
```

Then sign in from the command line (use the account you just created) and call it properly:

```bash
CLIENT=$(jq -r .TodoNotesStack.UserPoolClientId outputs.json)
read -p "Email: " EMAIL; read -s -p "Password: " PASSWORD; echo
TOKEN=$(aws cognito-idp initiate-auth --client-id $CLIENT --auth-flow USER_PASSWORD_AUTH \
  --auth-parameters USERNAME="$EMAIL",PASSWORD="$PASSWORD" --query AuthenticationResult.IdToken --output text)

curl -s ${API}notes -H "Authorization: $TOKEN"                                   # your notes
curl -s -X POST ${API}notes -H "Authorization: $TOKEN" -H "Content-Type: application/json" \
  -d '{"title":"From curl","content":"An explicit deny always wins."}'           # 201 and the new note
curl -s -X POST ${API}notes/any/translate -H "Authorization: $TOKEN" -H "Content-Type: application/json" \
  -d '{"text":"An explicit deny always wins.","targetLanguage":"es"}'            # the Spanish text
```

What was checked when this lab was last run (December 2026): the site and a deep link return 200; the API returns 401 without a token; create, list, update and delete work; updating a note that does not exist returns 404; the speech link returns an MP3 and the same address without its signature returns 403; translate returns Spanish.

### 3. Try it yourself

1. **Find your note in DynamoDB.** Open the `TodoNotes` table in the console and choose *Explore table items*. What is in `userId`? Where did the Lambda function get it?
2. **Sign up a second user** and list notes. Why can they not see the first user's notes, although nothing in the code checks ownership? (Every query is keyed by the `userId` from the token.)
3. **Read the logs.** `aws logs tail /aws/lambda/TodoNotes-CRUD --since 10m` shows each request the function handled.
4. **Change the infrastructure.** In `cdk/lib/todonotes-stack.ts`, lower the WAF rate limit, run `cd cdk && npx cdk diff`, and read what would change before you deploy it.
5. **Read the generated template.** [cloudformation/template.json](cloudformation/template.json) is what CDK produced from the TypeScript (account number replaced by a placeholder). It is for reading: it points at code packages that only `cdk deploy` uploads, so deploy with the script.

### 4. Clean up

```bash
./destroy.sh
```

This deletes the stack, both buckets with their contents, the table with your notes, the user pool with its users, and the Lambda log groups.

---

## Project Layout

```
cdk/            the infrastructure: lib/todonotes-stack.ts is the whole stack
lambda/         crud, polly and translate functions (Node.js 22, no packages to install)
frontend/       React app (Vite), sign-in screens from Amplify UI
cloudformation/ the template CDK generates, for reading
deploy.sh       deploy backend, build and upload frontend
destroy.sh      delete everything
```

## Take It Further

| Gap in this lab | What fixes it |
|-----------------|---------------|
| The API accepts calls from any website (`Access-Control-Allow-Origin: *`) | Allow only the CloudFront domain |
| The API is not behind the web ACL (only CloudFront is) | A second, regional web ACL on the API stage |
| The audio link is not saved with the note, so it is gone after a reload | Store the object key on the note and sign a fresh link when the note is read |
| No automated tests or pipeline | Unit tests for the handlers and a CDK pipeline |
| One Region | DynamoDB global tables and a second API |

## More Reading

These guides came with the original lab. They were updated for the changes above but not re-tested line by line:
[AWS services guide](docs/AWS_SERVICES_GUIDE.md) ·
[service interactions](docs/SERVICE_INTERACTIONS.md) ·
[architecture](docs/ARCHITECTURE.md) ·
[API reference](docs/API.md) ·
[testing guide](docs/TESTING.md) ·
[developer story](docs/DEVELOPER_STORY.md) ·
[Mermaid diagrams](docs/MERMAID_DIAGRAMS.md)

## Troubleshooting

| Symptom | Likely cause |
|---------|--------------|
| `Deploy this lab in us-east-1` | Set `AWS_REGION=us-east-1` and run the script again. |
| The app loads but every call fails | `frontend/src/config.js` still has placeholders: run `./deploy.sh` again so it is rewritten and rebuilt. |
| No verification email | Check spam. The default Cognito sender is limited to 50 emails a day. |
| `destroy.sh` reports `DELETE_FAILED` | Run it again. Deleting many Lambda permissions at once sometimes collides; the script already retries once. |

---

## License

MIT License - Free to use for learning and commercial projects.

---

Created by **[Shashank Chinchli](https://www.linkedin.com/in/shashankk/)** ([GitHub: schinchli](https://github.com/schinchli)), an AWS Solutions Architect and Golden Jacket Holder, as part of the *Architecting on AWS Hands-on Labs Series*.
