def lambda_handler(e,context):
    print("hello")

    return{
        "statusCode": 200,
        "body": "Lambda is runnning"
    }
