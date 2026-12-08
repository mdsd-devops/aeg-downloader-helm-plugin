# aeg-downloader-helm-plugin

## How To Use

### Install

```bash
helm plugin install https://github.com/mdsd-devops/aeg-downloader-helm-plugin
```

### Use with Google Secret Manager

```bash
# Authenticate might required at local:
gcloud auth application-default login

# Render some chart
GCP_PROJECT_ID=123
GCP_SECRET_NAME=secret_name
GCP_SECRET_VERSION=1

helm template <release-name> <chart> -f gsm://projects/$GCP_PROJECT_ID$/secrets/$GCP_SECRET_NAME$/versions/$GCP_SECRET_VERSION
```

## Working with AEG Product

### AEG-managed GitHub Action Runner

Pre-requisite: Grant the GitHub Action Runner permission to access the Google Secret Manager.
```bash
SECRET_NAME=your-secret-name
GITHUB_ORG=my-ghe-org
GCP_MEMBER=principalSet://iam.googleapis.com/projects/283384324242/locations/global/workloadIdentityPools/aeg-prod-r.svc.id.goog/namespace/t-arc-${GITHUB_ORG}

gcloud secrets add-iam-policy-binding $SECRET_NAME \
  --member=$GCP_MEMBER \
  --role="roles/secretmanager.secretAccessor"
```

### AEG-managed ArgoCD

TBD
