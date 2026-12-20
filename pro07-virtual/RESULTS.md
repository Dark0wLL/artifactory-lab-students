# PRO07 — Virtual Repository

## 1. Конфигурация

Repository Key: myapp-all
Repository Type: Virtual
Package Type: Maven

Included Repository:
- maven-central

## 2. Проверка загрузки

Artifact: junit-4.13.2.jar
Version: 4.13.2

URL:
http://localhost:8081/artifactory/myapp-all/junit/junit/4.13.2/junit-4.13.2.jar

HTTP Response: 200
Downloaded size: 384581 bytes
Download time: 0.030721 s

## 3. Проверка целостности

File type: ZIP archive (JAR)
Command: unzip -t
Result: No errors detected in compressed data.

## 4. Порядок поиска и Dependency Confusion

Artifactory searches repositories in the order
configured in the Virtual Repository.

If the same artifact path exists in both Local
and Remote, the repository with higher priority
in the search order is selected.

Local should be placed before Remote to ensure
that trusted internal artifacts take precedence
over external packages with the same name.

This helps protect against Dependency Confusion,
where a malicious external package could replace
an expected internal dependency.

## Итог

Virtual Repository создан.
Загрузка через myapp-all успешна.
HTTP 200.
JAR integrity check passed.

PASSED
