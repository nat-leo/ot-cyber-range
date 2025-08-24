# OT Cyber Range
PLCs, are servers, and SCADA is the client. This project takes the [pymodbus](https://pymodbus.readthedocs.io/en/latest/) and creates a mini OT environment.


## OT Cyber Range
1. PLC x1 at 0.0.0.0:1502
2. SCADA x1 at 127.0.0.1:1502

Currently, the OT network is one server acting as a PLC, and a client that sends two requests: read coils and read holding registers. The PLC communicates with the SCADA using unencrypted MODBUS/TCP. You can use wireshark to capture the traffic between the PLC and SCADA.

## Usage
Navigate to the folder directory and run:
```
chmod +x start_client_server.sh
./start_client_sever.sh
```

Debugging logs are stored at `logs/server.out`

## References
- [pymodbus](https://pymodbus.readthedocs.io/en/latest/)
