import os
import boto3
from botocore.client import Config

def get_s3_client():
    # Target MinIO locally
    return boto3.client(
        's3',
        endpoint_url='http://minio:9000',
        aws_access_key_id='minio_admin',
        aws_secret_access_key='minio_pass',
        config=Config(signature_version='s3v4'),
        region_name='us-east-1'
    )
