# Deployment

The docs page at https://ip.audvy.me/api is a static site in the S3 bucket **`ip.audvy.me.api.get`** (`us-east-1`).
GitHub Actions builds it and uploads it on every push to `main`.

## What gets deployed

`python3 build_site.py` writes the site to `dist/`:

| Object | Content-Type | Cache-Control |
| --- | --- | --- |
| `api.html` | `text/html; charset=utf-8` | `public, max-age=300` |
| `styles.css` | `text/css; charset=utf-8` | `public, max-age=86400` |
| `docs.js` | `text/javascript; charset=utf-8` | `public, max-age=86400` |
| `examples.js` | `text/javascript; charset=utf-8` | `public, max-age=86400` |
| `icon.ico` | `image/x-icon` | `public, max-age=86400` |
| `logo.png` | `image/png` | `public, max-age=86400` |

In the repository, `api.html` links to `styles.css`, `docs.js`, `examples.js` and `icon.ico` by relative path, so you can preview it by opening the file. The page is served from `ip.audvy.me/api`, where those relative links would break, so the build rewrites them to absolute bucket URLs with a content hash, e.g. `https://s3.us-east-1.amazonaws.com/ip.audvy.me.api.get/styles.css?v=9030d8c4e2`. When a file changes, its URL changes too, so visitors get the new version immediately even though assets are cached for a day.

The build also regenerates `examples.js` from `examples/` and adds `<meta name="build" content="<commit>">` to the page, so you can see which commit is live.

`prism.css` and `prism.js` in the bucket are no longer used; highlighting now comes from cdnjs. The workflow leaves them alone, and you can delete them whenever you like.

## GitHub Actions (`.github/workflows/deploy-s3.yml`)

| Event | What happens |
| --- | --- |
| Pull request to `main` | Build, check that `examples.js` is up to date, syntax-check the JavaScript, check every asset link was rewritten, and upload `dist/` as an artifact |
| Push to `main` / manual run | All of the above, then upload to S3 (assets first, `api.html` last), optionally invalidate CloudFront, and verify the files are live |

The deploy job uses the `production` environment. In **Settings → Environments** you can add required reviewers so each deploy waits for approval.

## One-time AWS setup

### 1. Let GitHub sign in to AWS (OIDC, recommended)

Create the identity provider once per AWS account (skip if it already exists):

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com
```

Create a role, e.g. `github-actions-ip-audvy-me-api-docs`, with this trust policy:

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

Attach this permissions policy:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:GetObject"],
      "Resource": "arn:aws:s3:::ip.audvy.me.api.get/*"
    }
  ]
}
```

Add `"s3:PutObjectAcl"` to the actions only if you set `S3_OBJECT_ACL`. If you use CloudFront, also allow `cloudfront:CreateInvalidation` on your distribution.

### 2. Configure the repository

**Settings → Secrets and variables → Actions:**

| Name | Kind | Value |
| --- | --- | --- |
| `AWS_ROLE_ARN` | secret | ARN of the role above |
| `S3_BUCKET` | variable | Optional, defaults to `ip.audvy.me.api.get`. The bare name, `s3://ip.audvy.me.api.get` and `arn:aws:s3:::ip.audvy.me.api.get` all work. |
| `AWS_REGION` | variable | Optional, defaults to `us-east-1` |
| `S3_OBJECT_ACL` | variable | Optional. Set to `public-read` only if the bucket makes objects public with ACLs. Leave it unset if a bucket policy does this (the default for new buckets, where ACLs are disabled). |
| `CLOUDFRONT_DISTRIBUTION_ID` | variable | Optional. If `/api` goes through a CloudFront distribution, it is invalidated after each deploy. |

If you'd rather not use OIDC, leave `AWS_ROLE_ARN` empty and set the `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` secrets from an IAM user with the same permissions.

## Deploying by hand

```bash
python3 build_site.py
aws s3 cp dist/ s3://ip.audvy.me.api.get/ --recursive --exclude "api.html"
aws s3 cp dist/api.html s3://ip.audvy.me.api.get/api.html --content-type "text/html; charset=utf-8"
```

## Rolling back

Revert the commit on `main` and push, or re-run an older successful workflow run from the Actions tab. Enabling **bucket versioning** also lets you restore earlier object versions from the S3 console.
