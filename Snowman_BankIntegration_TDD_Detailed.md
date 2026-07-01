# Technical Design Document

**Project Name**: Zinka Bank Integration
**Client Name**: Zinka Logistics
**Prepared By**: Antigravity (Microsoft Dynamics 365 Business Central Technical Architect)
**Created Date**: 09-01-2026
**Version**: 2.0

| Version | Date | Author | Changes | Remarks |
| :--- | :--- | :--- | :--- | :--- |
| 1.0 | 22-12-2025 | Raja Vignesh R | Initial Requirement | Base Draft |
| 2.0 | 09-01-2026 | Antigravity | Detailed Technical Design | Full Architecture |

---

## 1. Introduction

### Purpose of the Document
The purpose of this document is to define the technical architecture, design specifications, and implementation details for the Bank Integration solution within Microsoft Dynamics 365 Business Central (BC) for Zinka wman Logistics. It serves as the primary reference for developers to implement the solution in adherence to business requirements and technical best practices.

### Intended Audience
- Technical Consultants / Developers
- Solution Architects
- Project Managers
- Client IT Team

---

## 2. Architecture Overview

### High-Level Integration Flow
The integration uses a REST-based synchronous communication model between Business Central and Axis Bank.

1.  **Initiation**: User posts a Payment Journal in BC.
2.  **Trigger**: The posting routine triggers a request to the `Wrapper API Codeunit`.
3.  **Processing**: BC constructs a JSON payload, encrypts it (AES-128), and sends it via `HttpClient` to Axis Bank's `Fund Transfer API`.
4.  **Response**: Axis Bank returns an immediate synchronous response (Accepted/Rejected).
5.  **Status Update**: BC parses the response and updates the `Axis Bank Staging` table.
6.  **Callback**: For asynchronous status updates, Axis Bank calls a published BC Web Service (Callback API).
7.  **Reconciliation**: A scheduled job (optional) or manual action triggers the `Get Status API` for pending transactions.

### Error and Retry Flow
- **Connection Errors**: Handled via `TryFunction` with exponential backoff (if configured) or logged for manual retry.
- **Business Errors**: Validated locally before API call (Pre-validation). API-level business errors are logged in `Axis Error Log` and the transaction is marked as 'Failed'.

---

## 3. Technical Architecture

### Codeunit Responsibilities
The solution follows a "Separation of Concerns" pattern:
- **Wrapper Codeunit**: Entry point for all external calls. Manages the high-level flow.
- **JSON Builder**: Purely functional codeunit to construct Request JSONs.
- **Encryption**: Handles AES-128 encryption/decryption and Checksum generation.
- **Connector**: low-level `HttpClient` management, headers, and raw response handling.
- **Parser**: Parses JSON responses into AL data structures.
- **Callback Processor**: Handles incoming requests from the Bank.

### Security Handling
- **Encryption**: Request body encrypted using AES-128-ECB/CBC (as per Bank spec).
- **Checksum**: SHA-256/MD5 checksum generation for integrity.
- **Headers**: Secure handling of `Client-ID`, `Client-Secret`, and `Token` in request headers.

---

## 4. AL Objects List

| Object Type | ID | Name | Purpose |
| :--- | :--- | :--- | :--- |
| Table | 90000 | Axis Bank Setup | Configuration for URLs, Secrets, Keys. |
| Table | 90001 | Axis Bank Staging | Stores transaction lifecycle, UTR, Status. |
| Table | 90002 | Axis Error Log | Detailed error tracing for API calls. |
| Table | 90003 | Axis API Log | Raw Request/Response logging for audit. |
| Page | 90000 | Axis Bank Setup | Setup UI. |
| Page | 90001 | Axis Bank Staging List | Monitoring screen for transactions. |
| Page | 90002 | Axis API Logs | View raw logs. |
| Page Ext | 90000 | Vendor Bank Account Ext | Adds Axis specific fields (Bene Code). |
| Codeunit | 90005 | Axis Workflow Mgmt | Main orchestration wrapper. |
| Codeunit | 90006 | Axis Request Builder | JSON creation logic. |
| Codeunit | 90007 | Axis Security Mgmt | Encryption and Checksum logic. |
| Codeunit | 90008 | Axis HTTP Connector | HttpClient generic methods. |
| Codeunit | 90009 | Axis Response Parser | JSON parsing logic. |
| Codeunit | 90010 | Axis Callback API | Exposed web service for bank callbacks. |
| Enum | 90000 | Axis Payment Status | Initiated, Success, Failed, Pending. |
| PermissionSet | 90000 | Axis Admin | Full access to Axis objects. |

---

## 5. AL Codeunit Design

### 5.1 Codeunit 90005: Axis Workflow Mgmt
**Purpose**: Orchestrates the payment process. Called from Payment Journal.

**Public Procedures**:
- `ProcessPayment(GenJnlLine: Record "Gen. Journal Line")`
    - **Logic**:
        1. Validate `GenJnlLine` (Amount > 0, Bene details exists).
        2. Insert/Update `Axis Bank Staging` with status 'Initiated'.
        3. Call `Axis Request Builder.BuildTransferRequest`.
        4. Call `Axis Security Mgmt.EncryptPayload`.
        5. Call `Axis HTTP Connector.SendRequest`.
        6. Call `Axis Response Parser.ParseTransferResponse`.
        7. Update `Axis Bank Staging` with result.
        8. If Error, Log to `Axis Error Log`.

### 5.2 Codeunit 90006: Axis Request Builder
**Purpose**: Constructs JSON Payloads.

**Public Procedures**:
- `BuildTransferRequest(StagingRec: Record "Axis Bank Staging"): JsonObject`
    - **Logic**:
        1. Initialize `JsonObject`.
        2. Add `transferPaymentRequest`.
        3. Add `paymentDetails` (Amount, Mode, BeneAccount, RemitterAccount).
        4. Add `corpCode`, `channelId` from Setup.
        5. Return `JsonObject`.

### 5.3 Codeunit 90007: Axis Security Mgmt
**Purpose**: Handles Crypto operations.

**Public Procedures**:
- `GenerateChecksum(Payload: Text): Text`
    - **Logic**: Compute hash (SHA256) of Payload + Salt.
- `EncryptPayload(Payload: Text): Text`
    - **Logic**: Encrypt using AES-128 defined in Setup.

### 5.4 Codeunit 90008: Axis HTTP Connector
**Purpose**: Manages HTTP communication.

**Public Procedures**:
- `SendRequest(Endpoint: Text; Method: Enum "Http Method"; Payload: Text; Headers: Dictionary): HttpResponseMessage`
    - **Logic**:
        1. Initialize `HttpClient`.
        2. Add Headers (Authorization, Custom Bank Headers).
        3. Send Request (POST/GET).
        4. Log raw request/response to `Axis API Log`.
        5. Return Response.

### 5.5 Codeunit 90010: Axis Callback API
**Purpose**: Exposed as Web Service for Bank.

**Public Procedures**:
- `UpdateStatus(CRN: Code[30]; BankReference: Text; Status: Text): Text`
    - **Logic**:
        1. Find `Axis Bank Staging` by CRN.
        2. If not found, return "Transaction Not Found".
        3. Validated Token/Auth in header.
        4. Update Status (Success/Failure) and UTR.
        5. Return "Success" JSON.

---

## 6. Table Design

### 6.1 Table 90001: Axis Bank Staging
**Purpose**: Main transaction table.

| Field ID | Field Name | Data Type | Source | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Entry No. | Integer | System | PK |
| 2 | Document No. | Code[20] | Gen. Jnl | Link to BC Doc |
| 3 | CRN | Code[30] | System | Idempotency Key |
| 4 | Vendor No. | Code[20] | Gen. Jnl | Vendor Ref |
| 5 | Amount | Decimal | Gen. Jnl | Transaction Value |
| 6 | UTR No. | Text[50] | API | Bank Reference |
| 7 | Payment Status | Enum | System | Lifecycle status |
| 8 | Bank Response Msg | Text[250] | API | Error/Success Msg |
| 9 | API Request ID | Guid | System | Link to Log |

**Keys**: PK(Entry No.), Key1(CRN), Key2(Document No.).

### 6.2 Table 90003: Axis API Log
**Purpose**: Audit trail for raw requests.

| Field ID | Field Name | Data Type | Purpose |
| :--- | :--- | :--- | :--- |
| 1 | Log ID | Integer | PK |
| 2 | Endpoint | Text[250] | Target URL |
| 3 | Request Body | Blob | Raw JSON (Encrypted) |
| 4 | Response Body | Blob | Raw JSON |
| 5 | HTTP Status | Integer | 200, 400, 500 etc |
| 6 | Timestamp | DateTime | Time of call |

---

## 7. Field Mapping

### Payment Initiation (BC -> API)

| BC Field | API Field | Description |
| :--- | :--- | :--- |
| `Axis Bank Staging`.CRN | `custUniqRef` | Unique Reference |
| `Axis Bank Setup`.CorpCode | `corpCode` | Corporate Identifier |
| `Axis Bank Staging`.Amount | `txnAmount` | Transaction Amount |
| `Vendor Bank`.Account No | `beneAccNo` | Beneficiary Account |
| `Vendor Bank`.IFSC | `beneIFSC` | Beneficiary IFSC |
| `Gen. Jnl`.Doc No | `payoutRef` | Payment Reference |
| System.CurrentDateTime | `reqDateTime` | Timestamp |

### Response (API -> BC)

| API Field | BC Field | Description |
| :--- | :--- | :--- |
| `status` | `Axis Bank Staging`.Status | API Acceptance Status |
| `message` | `Axis Bank Staging`.`Bank Response Msg` | Description |
| `utrNo` | `Axis Bank Staging`.`UTR No.` | (If available synchronously) |

---

## 8. API Design

### 8.1 Fund Transfer API
- **Endpoint**: `https://[bank-host]/transfer`
- **Method**: POST
- **Headers**:
    - `Content-Type`: `application/json`
    - `X-IBM-Client-Id`: `[Secret]`
- **Request Structure**:
```json
{
  "transferPaymentRequest": {
    "subHeader": { ... },
    "paymentDetails": { ... }
  }
}
```

### 8.2 Get Status API
- **Endpoint**: `https://[bank-host]/status`
- **Method**: POST
- **Request**: `{ "crn": "VALUE" }`

---

## 9. Callback API Design

### Endpoint Exposure
BC will expose `AxisCallbackAPI` codeunit as a SOAP/OData/API wrapper endpoint.
- **URL**: `https://api.businesscentral.dynamics.com/v2.0/.../ODataV4/AxisCallback`
- **Authentication**: Basic Auth (Service to Service) or OAuth (if supported by Bank).
- **Logic**: Bank posts status updates to this endpoint.

---

## 10. Error Handling Strategy

1.  **Validation Errors**:
    - Invalid IFSC/Amount detected *before* HTTP call.
    - Action: Error thrown in BC UI. No API call made.
2.  **Timeout/Network Errors**:
    - `HttpClient` throws generic network error.
    - Action: Log to `Axis Error Log`. Status remains 'Initiated'. User can 'Retry'.
3.  **Bank Application Errors** (HTTP 200 but Success=False):
    - Action: Parse "errorMessage". Update Status to 'Failed'. Log error.

---

## 11. Logging & Audit Trail

- **What**: Every outbound HTTP request and inbound response is logged.
- **Where**: `Axis API Log` table.
- **Retention**: Periodic cleanup job (Retention Policy) to delete logs > 365 days.
- **Sensitive Data**: Request Body stored in BLOB. If 'Masking' enabled in Setup, Account Numbers are masked before logging.

---

## 12. Security Considerations

1.  **Secrets Storage**: `Client Secret` and `Encryption Key` stored in **Isolated Storage** (preferred) or masked text fields in Setup table (Legacy).
2.  **HTTPS**: Mandatory for all communications.
3.  **Access Control**: Only users with `Axis Admin` permission set can view API Logs or Setup.

---

## 13. Assumptions & Constraints
1.  **Connectivity**: BC environment allows outbound traffic to Axis Bank IPs.
2.  **Currency**: Integration supports INR only.
3.  **Volume**: Designed for synchronous volume of ~500 txns/day. High volume bulk payments may require batch/file-based approach (out of scope).
4.  **Encryption**: Bank provides compatible AES-128 libraries or standard algorithms are sufficient.

## 14. Open Points / Future Enhancements
- **Bulk Payments**: Support for file-based upload for handling 1000+ lines.
- **Auto-Reconciliation**: Automatically reconciling Bank Ledger Entries upon successful callback.
