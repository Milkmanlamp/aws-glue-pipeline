import requests
import json
import boto3

s3 = boto3.client('s3')

def lambda_handler(event, context):
    response = requests.get("https://jsonplaceholder.typicode.com/users", timeout=5)
    response.raise_for_status()
    data = response.json()
    json_str = json.dumps(data)

    name = data[0]['name']
    bucket_name = "danny-6526-bronze-data"
    file_key = "raw_data/user_data.json"

    s3.put_object(
        Bucket=bucket_name,
        Key=file_key,
        Body=json_str,
        ContentType="application/json"
    )

    return {
        "statusCode": 200,
        "body": json.dumps(f"Hello, {name}!")
    }
