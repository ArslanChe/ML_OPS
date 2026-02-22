# API Documentation

## Existing Endpoints (Homework1)
- GET /health -> Checks if the application is running.
- POST /predict -> Predicts based on input data.

## Planned Endpoints
- **POST /datasets/{dataset_name}/infer_schema**
  - Request: 
    ```
    POST /datasets/my_dataset/infer_schema
    Content-Type: application/json

    {
      "data": [
        {"column1": "value1", "column2": "value2"},
        ...
      ]
    }
    ```
  - Response:
    ```
    HTTP/1.1 200 OK
    Content-Type: application/json

    {
      "schema": {
        "columns": ["column1", "column2"],
        "dtypes": {"column1": "str", "column2": "int"}
      }
    }
    ```

- **GET /datasets/{dataset_name}/schema**
  - Response:
    ```
    HTTP/1.1 200 OK
    Content-Type: application/json

    {
      "schema": {
        "columns": ["column1", "column2"],
        "dtypes": {"column1": "str", "column2": "int"}
      }
    }
    ```

## Validation Rules for Predict:
- dict: required keys ⊆ provided keys
- list: len == number of schema columns
- ошибки 400 с expected/missing

