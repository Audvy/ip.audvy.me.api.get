# Deployment

The ip.audvy.me/api documentation page runs on AWS Lambda (.NET 8, `dotnet8` runtime, x86_64) as the function **`ip-audvy-me-api`** in `us-east-1`.

## GitHub Actions

`.github/workflows/lambda.yml` runs on:

| Event | What happens |
| --- | --- |
| Pull request to `main` | Restore, build, run tests, publish (`linux-x64`, ReadyToRun) and upload `lambda.zip` as an artifact |
| Push to `main` / manual run | All of the above, then deploy to Lambda, publish a numbered version, and smoke-test it with `.github/lambda-smoke-event.json` |

The deploy job uses the `production` environment. In **Settings → Environments** you can add required reviewers so each deploy waits for approval.

The first run **creates** the function, so set the repository variable `LAMBDA_ROLE_ARN` to an execution role first. A role with only the `AWSLambdaBasicExecutionRole` managed policy is enough.

## One-time AWS setup

### 1. Let GitHub sign in to AWS (OIDC, recommended)

Create the identity provider once per AWS account (skip if it already exists):

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com
```

Create a role, e.g. `github-actions-ip-audvy-me`, with this trust policy:

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": { "Federated": "arn:aws:iam::<account-id>:oidc-provider/token.actions.githubusercontent.com" },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": { "token.actions.githubusercontent.com:aud": "sts.amazonaws.com" },
      "StringLike": { "token.actions.githubusercontent.com:sub": "repo:Audvy/ip.audvy.me.api.get:environment:production" }
    }
  }]
}
```

To share one role across the three Lambda repos, use a list of `sub` values:
`repo:Audvy/ipaudvymeroot:*`, `repo:Audvy/ip-audvy-me-json:*`, `repo:Audvy/ip.audvy.me.api.get:*`.

Attach this permissions policy:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "lambda:GetFunction",
        "lambda:CreateFunction",
        "lambda:UpdateFunctionCode",
        "lambda:PublishVersion",
        "lambda:InvokeFunction"
      ],
      "Resource": "arn:aws:lambda:us-east-1:<account-id>:function:ip-audvy-me-api*"
    },
    {
      "Effect": "Allow",
      "Action": "iam:PassRole",
      "Resource": "<execution role ARN>",
      "Condition": { "StringEquals": { "iam:PassedToService": "lambda.amazonaws.com" } }
    }
  ]
}
```

(`CreateFunction` and `iam:PassRole` are only used when the function doesn't exist yet.)

### 2. Configure the repository

**Settings → Secrets and variables → Actions:**

| Name | Kind | Value |
| --- | --- | --- |
| `AWS_ROLE_ARN` | secret | ARN of the role above |
| `LAMBDA_ROLE_ARN` | variable | Lambda execution role (only needed to create the function) |
| `LAMBDA_FUNCTION_NAME` | variable | Optional, defaults to `ip-audvy-me-api` |
| `AWS_REGION` | variable | Optional, defaults to `us-east-1` |

If you'd rather not use OIDC, leave `AWS_ROLE_ARN` empty and set the `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` secrets from an IAM user with the same permissions.

## Switching /api from S3 to the Lambda

The docs page used to be static files in the `ip.audvy.me.api.get` S3 bucket. The new `ip-audvy-me-api` Lambda serves the whole page in one response, with CSS, JavaScript, example code and icon inlined, so only one route is needed:

1. Run the workflow once to create the function. Set `LAMBDA_ROLE_ARN` first (see below).
2. In API Gateway, point the `GET /api` method at the `ip-audvy-me-api` function using **Lambda proxy integration**, then deploy the stage.
   Keep `/api/json` pointing at `ip-audvy-me-json`; API Gateway matches the more specific path.
3. When prompted, allow API Gateway to invoke the function. Or run:
   ```bash
   aws lambda add-permission --function-name ip-audvy-me-api --statement-id apigateway-get-api \
     --action lambda:InvokeFunction --principal apigateway.amazonaws.com \
     --source-arn "arn:aws:execute-api:us-east-1:<account-id>:<api-id>/*/GET/api"
   ```

To preview locally, open `api.html` in a browser; it loads `styles.css`, `examples.js` and `docs.js` from the same folder.

## Deploying by hand

```bash
dotnet publish ipaudvymeapi/ipaudvymeapi.csproj -c Release -r linux-x64 --self-contained false -o publish
(cd publish && zip -qr ../lambda.zip .)
aws lambda update-function-code --function-name ip-audvy-me-api --zip-file fileb://lambda.zip
```

## Rolling back

Every deploy publishes a numbered version, and the Actions run summary shows which one. To roll back, point your API Gateway integration (or an alias) at an earlier version. Alternatively, re-run an older workflow run from the Actions tab.
