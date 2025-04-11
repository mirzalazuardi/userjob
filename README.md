# Take Home Test

## Goals

1. **Implementasikan Unit Test**
   - Buatlah unit test yang komprehensif untuk memastikan semua fungsi dalam proyek ini bekerja seperti yang diharapkan.
   - Pastikan semua tes berjalan dengan baik dan mencapai tingkat cakupan yang memadai.

2. **Implementasikan Caching** (Optional)
   - Tambahkan mekanisme caching untuk meningkatkan performa aplikasi.
   - Pastikan bahwa sistem caching berfungsi dengan baik dan tidak mengganggu logika utama aplikasi.

## Poin Penilaian

Ketika menyelesaikan tugas ini, kami akan menilai:

- Kualitas dan cakupan unit test.
- Implementasi caching (optional).
- Kualitas refactoring dan keterbacaan kode.

## Note
- Anda bisa menggunakan gem rspec untuk unit test
- Anda bisa menggunakan cache built-in rails atau third party sesuai pilihan Anda

## Feature changes
- menambahkan filter pada setiap method index, pengunaan predicate nya bisa klik [disini](https://activerecord-hackery.github.io/ransack/getting-started/using-predicates/)

## Spec documentation

```text
Job
  Associations
    is expected to belong to user required: true
  Validations
    is expected to validate that :title cannot be empty/falsy
    is expected to validate that :description cannot be empty/falsy
    is expected to validate that :status cannot be empty/falsy
    is expected to validate that :status is either ‹"pending"›, ‹"in_progress"›, or ‹"completed"›
  Validations
    behaves like valid job validator
      is invalid without a title
      is invalid without a description
      is invalid without a status
      is invalid with a status not in STATUSES
      is valid with a status in STATUSES

User
  Associations
    is expected to have many jobs dependent => destroy
  Validations
    is expected to validate that :name cannot be empty/falsy
    is expected to validate that :email cannot be empty/falsy
    is expected to validate that :email is case-insensitively unique
    is expected to validate that :phone cannot be empty/falsy
    is expected to allow :email to be ‹"user@example.com"›
    is expected not to allow :email to be ‹"userexample.com"›
  Validations
    behaves like valid user validator
      is invalid without a name
      is invalid without an email
      is invalid without a phone
      rejects an invalid email format
      accepts a valid email format
      is invalid with duplicate email (case-insensitive)

Jobs API
  GET /api/v1/jobs
    when fetching all jobs
      returns all jobs
    when fetching jobs by user_id
      returns jobs for the specified user
  GET /api/v1/jobs/:id
    when the job exists
      returns the job
    when the job does not exist
      returns a not found message
  POST /api/v1/jobs
    when the request is valid
      creates a job
    Validations
      behaves like valid job validator
        is invalid without a title
        is invalid without a description
        is invalid without a status
        is invalid with a status not in STATUSES
        is valid with a status in STATUSES
  PUT /api/v1/jobs/:id
    when the job exists
      updates the job
    when the job does not exist
      returns a not found message
  DELETE /api/v1/jobs/:id
    when the job exists
      deletes the job
    when the job does not exist
      returns a not found message

Users API
  GET /api/v1/users
    returns users
    returns status code 200
  GET /api/v1/users/:id
    when the record exists
      returns the user
      returns status code 200
    when the record does not exist
      returns status code 404
      returns a not found message
  POST /api/v1/users
    Validations
      behaves like valid user validator
        is invalid without a name
        is invalid without an email
        is invalid without a phone
        rejects an invalid email format
        accepts a valid email format
        is invalid with duplicate email (case-insensitive)
    when the request is valid
      creates a user
      returns status code 201
  PUT /api/v1/users/:id
    when the record exists
      updates the record
      returns status code 200
    when the request is invalid
      returns status code 422
      returns a validation failure message
  DELETE /api/v1/users/:id
    returns status code 204

Finished in 2.03 seconds (files took 1.48 seconds to load)
56 examples, 0 failures
```
