# Amazon ECR equivalent (not run: needs an AWS account)

```bash
aws ecr create-repository --repository-name nextwork-flask-backend \
  --image-scanning-configuration scanOnPush=true --region <region>
aws ecr get-login-password --region <region> | \
  docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com
docker build -t nextwork-flask-backend backend
docker tag nextwork-flask-backend:latest <account-id>.dkr.ecr.<region>.amazonaws.com/nextwork-flask-backend:latest
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/nextwork-flask-backend:latest
```
