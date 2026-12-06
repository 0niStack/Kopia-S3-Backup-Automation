#!/usr/bin/env bash
# Create the private S3 bucket + IAM policy file. Needs aws CLI with admin-ish creds.
source "$(dirname "$0")/common.sh"
if aws s3api head-bucket --bucket "$S3_BUCKET" 2>/dev/null; then
  echo "Bucket $S3_BUCKET already exists"
else
  if [ "$S3_REGION" = "us-east-1" ]; then
    aws s3api create-bucket --bucket "$S3_BUCKET" --region "$S3_REGION"
  else
    aws s3api create-bucket --bucket "$S3_BUCKET" --region "$S3_REGION" \
      --create-bucket-configuration LocationConstraint="$S3_REGION"
  fi
fi
aws s3api put-public-access-block --bucket "$S3_BUCKET" \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-encryption --bucket "$S3_BUCKET" \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
sed "s/BUCKET_NAME/$S3_BUCKET/g" iam-policy.json > iam-policy.generated.json
echo "Bucket ready. Create an IAM user and attach iam-policy.generated.json, then put its keys in .env"
