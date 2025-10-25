# TeleMed

A comprehensive smart contract system for tracking telehealth appointments, remote monitoring devices, and digital health adoption metrics on the Stacks blockchain.

## Overview

TeleMed is a decentralized healthcare platform that enables secure management of virtual care services, patient-provider interactions, and remote health monitoring. Built with Clarity on the Stacks blockchain, it provides transparent, immutable tracking of telehealth operations while maintaining data integrity and access controls.

## Features

- **Provider Management**: Healthcare provider registration with specialization and licensing verification
- **Patient Registration**: Secure patient onboarding with demographic information
- **Appointment Scheduling**: Complete lifecycle management for telehealth appointments
- **Status Tracking**: Real-time appointment status monitoring (scheduled, completed, cancelled, no-show)
- **Remote Device Integration**: Support for multiple medical device types and readings
- **Device Reading Storage**: Immutable storage of health metrics from connected devices
- **Provider Ratings**: Patient feedback system for healthcare providers
- **Regional Analytics**: Track digital health adoption rates across geographic regions
- **Access Control**: Role-based permissions for patients, providers, and administrators

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Supported Device Types
1. Blood Pressure Monitor (Type 1)
2. Glucose Monitor (Type 2)
3. Heart Rate Monitor (Type 3)
4. Pulse Oximeter (Type 4)
5. Weight Scale (Type 5)

### Appointment Status Codes
- `STATUS-SCHEDULED` (1): Appointment is scheduled
- `STATUS-COMPLETED` (2): Appointment completed successfully
- `STATUS-CANCELLED` (3): Appointment cancelled
- `STATUS-NO-SHOW` (4): Patient did not attend

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14 or higher (for testing)
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TeleMed
```

2. Navigate to the contract directory:
```bash
cd TeleMed_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Provider Registration

Register a healthcare provider on the platform:

```clarity
(contract-call? .TeleMed register-provider
    "Dr. Jane Smith"
    "Cardiology"
    "MD-12345-CA")
```

### Patient Registration

Register a patient account:

```clarity
(contract-call? .TeleMed register-patient
    "John Doe"
    u19850615)  ;; Date of birth as uint (YYYYMMDD)
```

### Schedule an Appointment

Book a telehealth appointment:

```clarity
(contract-call? .TeleMed schedule-appointment
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; Provider principal
    u20240315  ;; Appointment date
    u30        ;; Duration in minutes
    u"Initial consultation for hypertension")
```

### Register a Remote Monitoring Device

Connect a health monitoring device:

```clarity
(contract-call? .TeleMed register-device
    u1                    ;; Device type (Blood Pressure)
    "BP-MONITOR-001"      ;; Device ID
    "Omron Healthcare")   ;; Manufacturer
```

### Submit Device Reading

Record a health metric reading:

```clarity
(contract-call? .TeleMed submit-reading
    u1          ;; Device ID
    u1          ;; Reading ID
    u12080      ;; Value (e.g., 120/80 encoded)
    u"Morning reading, patient fasting")
```

### Complete an Appointment

Mark an appointment as completed:

```clarity
(contract-call? .TeleMed complete-appointment u1)
```

### Rate a Provider

Provide feedback on a healthcare provider:

```clarity
(contract-call? .TeleMed rate-provider
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u5)  ;; Rating from 1-5
```

## Contract Functions Documentation

### Public Functions

#### Provider Management

**`register-provider`**
```clarity
(register-provider (name (string-ascii 100)) (specialization (string-ascii 100)) (license-number (string-ascii 50)))
```
Registers a new healthcare provider.
- **Parameters**: Provider name, medical specialization, license number
- **Returns**: `(ok true)` on success
- **Errors**: `err-already-exists` if provider already registered

**`deactivate-provider`**
```clarity
(deactivate-provider (provider principal))
```
Deactivates a provider account (owner or provider only).
- **Access**: Contract owner or the provider themselves
- **Returns**: `(ok true)` on success

#### Patient Management

**`register-patient`**
```clarity
(register-patient (name (string-ascii 100)) (date-of-birth uint))
```
Registers a new patient.
- **Parameters**: Patient name, date of birth (YYYYMMDD format)
- **Returns**: `(ok true)` on success
- **Errors**: `err-already-exists` if patient already registered

#### Appointment Management

**`schedule-appointment`**
```clarity
(schedule-appointment (provider principal) (appointment-date uint) (duration-minutes uint) (notes (string-utf8 500)))
```
Creates a new telehealth appointment.
- **Returns**: `(ok appointment-id)` with the new appointment ID
- **Errors**: `err-not-found` if patient or provider not registered, `err-unauthorized` if either account is inactive

**`complete-appointment`**
```clarity
(complete-appointment (appointment-id uint))
```
Marks an appointment as completed.
- **Access**: Patient or provider associated with the appointment
- **Returns**: `(ok true)` on success
- **Errors**: `err-invalid-status` if appointment is not in scheduled status

**`cancel-appointment`**
```clarity
(cancel-appointment (appointment-id uint))
```
Cancels a scheduled appointment.
- **Access**: Patient or provider associated with the appointment
- **Returns**: `(ok true)` on success

#### Device Management

**`register-device`**
```clarity
(register-device (device-type uint) (device-id (string-ascii 100)) (manufacturer (string-ascii 100)))
```
Registers a remote monitoring device for the calling patient.
- **Returns**: `(ok device-counter-id)` with the new device ID
- **Errors**: `err-not-found` if patient not registered

**`submit-reading`**
```clarity
(submit-reading (device-id uint) (reading-id uint) (value uint) (notes (string-utf8 200)))
```
Submits a health metric reading from a device.
- **Access**: Device owner (patient)
- **Returns**: `(ok true)` on success
- **Errors**: `err-unauthorized` if caller is not device owner

#### Rating & Analytics

**`rate-provider`**
```clarity
(rate-provider (provider principal) (rating uint))
```
Allows patients to rate healthcare providers.
- **Parameters**: Provider principal, rating (1-5)
- **Returns**: `(ok true)` on success
- **Errors**: `err-invalid-rating` if rating is outside 1-5 range

**`update-regional-adoption`**
```clarity
(update-regional-adoption (region (string-ascii 50)) (users-count uint) (appointments-count uint) (devices-count uint) (adoption-rate-pct uint))
```
Updates digital health adoption metrics for a region.
- **Access**: Contract owner only
- **Returns**: `(ok true)` on success

### Read-Only Functions

**`get-provider`**
```clarity
(get-provider (provider principal))
```
Retrieves provider information.

**`get-patient`**
```clarity
(get-patient (patient principal))
```
Retrieves patient information.

**`get-appointment`**
```clarity
(get-appointment (appointment-id uint))
```
Retrieves appointment details.

**`get-device`**
```clarity
(get-device (device-id uint))
```
Retrieves device information.

**`get-reading`**
```clarity
(get-reading (device-id uint) (reading-id uint))
```
Retrieves a specific device reading.

**`get-regional-adoption`**
```clarity
(get-regional-adoption (region (string-ascii 50)))
```
Retrieves adoption metrics for a specific region.

**`get-total-appointments`**
```clarity
(get-total-appointments)
```
Returns total number of appointments created.

**`get-total-completed-appointments`**
```clarity
(get-total-completed-appointments)
```
Returns total number of completed appointments.

**`get-adoption-rate`**
```clarity
(get-adoption-rate)
```
Calculates platform-wide adoption rate (completed appointments / total appointments * 100).

**`get-appointment-counter`**
```clarity
(get-appointment-counter)
```
Returns current appointment counter value.

**`get-device-counter`**
```clarity
(get-device-counter)
```
Returns current device counter value.

**`get-provider-counter`**
```clarity
(get-provider-counter)
```
Returns current provider counter value.

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .TeleMed ...)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Update configuration in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet first

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify on [Stacks Explorer](https://explorer.stacks.co/)

### Configuration Files

- `Clarinet.toml`: Main project configuration
- `settings/Devnet.toml`: Local development settings
- `settings/Testnet.toml`: Testnet deployment configuration
- `settings/Mainnet.toml`: Production deployment configuration

## Security Notes

### Access Control

- **Contract Owner**: Only the contract deployer can update regional adoption metrics
- **Provider Actions**: Providers can complete/cancel their own appointments and deactivate their accounts
- **Patient Actions**: Patients can schedule appointments, register devices, submit readings, and rate providers
- **Mutual Authorization**: Both patients and providers can complete or cancel appointments they're involved in

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Resource not found
- `u102`: Unauthorized access attempt
- `u103`: Resource already exists
- `u104`: Invalid status transition
- `u105`: Invalid rating value (must be 1-5)

### Best Practices

1. **Account Verification**: Always verify that patient and provider accounts are active before operations
2. **Status Management**: Appointments can only be completed or cancelled from scheduled status
3. **Device Ownership**: Only device owners can submit readings
4. **Immutable Records**: All appointments and readings are permanently stored on-chain
5. **Privacy**: Store only necessary identifiers on-chain; keep sensitive medical data off-chain
6. **Rating System**: Current implementation uses latest rating only; consider implementing average ratings in future versions

### Known Limitations

1. **Rating System**: Provider ratings store only the most recent rating, not an average
2. **No Reading History Queries**: Individual readings must be queried by specific device-id and reading-id
3. **No Appointment Search**: No built-in function to search appointments by date or patient
4. **No Refund Mechanism**: Contract does not handle payment or refund logic
5. **Block Height Timestamps**: Uses block height instead of actual timestamps for time tracking

### Security Recommendations

- Conduct thorough security audits before mainnet deployment
- Implement additional access controls for sensitive operations
- Consider implementing payment/escrow mechanisms for appointments
- Add emergency pause functionality for critical issues
- Implement comprehensive event logging for audit trails
- Consider adding IPFS/Gaia integration for detailed medical records
- Implement multi-signature requirements for contract upgrades

## Development

### Project Structure

```
TeleMed_contract/
├── contracts/
│   └── TeleMed.clar          # Main contract
├── settings/
│   ├── Devnet.toml           # Local settings
│   ├── Testnet.toml          # Testnet settings
│   └── Mainnet.toml          # Mainnet settings
├── tests/                     # Test files
├── Clarinet.toml             # Project configuration
├── package.json              # Node dependencies
└── tsconfig.json             # TypeScript configuration
```

### Testing

Run the test suite:
```bash
clarinet test
```

Run contract checks:
```bash
clarinet check
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support

For issues, questions, or contributions, please open an issue on the project repository.

## Disclaimer

This smart contract is provided as-is for telehealth tracking purposes. It is not intended to replace professional medical advice, diagnosis, or treatment. Always ensure compliance with HIPAA, GDPR, and other relevant healthcare regulations in your jurisdiction. Conduct thorough security audits before production deployment.
