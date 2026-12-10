
# Rideau Canal Real-Time Monitoring System

## 1. Project Description

This project implements a cloud-based real-time monitoring system for the Rideau Canal Skateway in Ottawa, Canada.

The system simulates IoT sensors, processes streaming data using Microsoft Azure services, stores aggregated readings, and displays ice conditions through a web-based dashboard.

All sensor readings are simulated for educational purposes.

## 2. Student Information

- **Name:** Kaveh Kheirabadi
- **Student ID:** 041297932
- **Course:** CST8916 - Remote Data and Real-Time Applications
- **Institution:** Algonquin College
- **Semester:** Fall 2026

### Project Repositories

- [Main Documentation Repository](https://github.com/kaveh-kheir-abadi/rideau-canal-monitoring)
- [Sensor Simulation Repository](https://github.com/kaveh-kheir-abadi/rideau-canal-sensor-simulation)
- [Web Dashboard Repository](https://github.com/kaveh-kheir-abadi/rideau-canal-dashboard)

## 3. Scenario Overview

The Rideau Canal Skateway requires continuous monitoring of environmental and ice conditions to support skater safety.

The objective of this project is to demonstrate how cloud-based services can collect, process, store, and visualize continuous sensor data.

The system monitors three locations:

- Dow's Lake
- Fifth Avenue
- National Arts Centre (NAC)

Each simulated sensor generates:

- Ice thickness (cm)
- Surface temperature (°C)
- Snow accumulation (cm)
- External temperature (°C)

## 4. System Architecture

![System Architecture](architecture/architecture-diagram.png)

### Data Flow

1. The Python simulator generates JSON sensor readings approximately every 10 seconds.
2. Azure IoT Hub receives telemetry from the three registered devices.
3. Azure Stream Analytics processes incoming events using five-minute tumbling windows.
4. Aggregated data is stored in Azure Cosmos DB.
5. Historical aggregated data is archived in Azure Blob Storage.
6. A Node.js and Express REST API retrieves data from Cosmos DB.
7. The web dashboard displays current conditions and historical trends.
8. The dashboard automatically requests updated data every 30 seconds.

### Azure Services

| Service | Purpose |
|---|---|
| Azure IoT Hub | Sensor data ingestion |
| Azure Stream Analytics | Real-time stream processing |
| Azure Cosmos DB | Storage of aggregated sensor readings |
| Azure Blob Storage | Historical data archival |
| Azure App Service | Hosting the web dashboard and REST API |

GitHub Actions provides automated build and deployment to Azure App Service.

## 5. Implementation Overview

### 5.1 IoT Sensor Simulation

The sensor simulator was developed using Python and the Azure IoT Device SDK.

Three virtual devices generate environmental readings using predefined random value ranges.

Device connection strings are stored in a local `.env` file and excluded from version control.

[Sensor Simulation Repository](https://github.com/kaveh-kheir-abadi/rideau-canal-sensor-simulation)

### 5.2 Azure IoT Hub

- Resource name: `rideau-canal-iothub-kaveh`
- Pricing tier: Free (F1)
- Authentication: Shared Access Signature
- Registered devices:
  - `dows-lake`
  - `fifth-avenue`
  - `nac`

![Registered IoT Devices](screenshots/01-iot-hub-devices.png)

### 5.3 Azure Stream Analytics

- Job name: `rideau-canal-asa-kaveh`
- Input: `SensorInput`
- Outputs: `CosmosOutput` and `BlobOutput`
- Window type: Tumbling Window
- Window duration: 5 minutes

The query groups incoming sensor readings by location and calculates:

- Average, minimum, and maximum ice thickness
- Average, minimum, and maximum surface temperature
- Maximum snow accumulation
- Average external temperature
- Reading count
- Safety status

### Safety Status Logic

| Status | Conditions |
|---|---|
| Safe | Average ice thickness >= 30 cm AND average surface temperature <= -2°C |
| Caution | Average ice thickness >= 25 cm AND average surface temperature <= 0°C, when Safe conditions are not met |
| Unsafe | All other conditions |

These classifications follow the assignment specifications and are not official ice safety recommendations.

### Stream Analytics Query

The complete query is available here:

[View Stream Analytics Query](stream-analytics/query.sql)

![Stream Analytics Query](screenshots/03-stream-analytics-query.png)

### 5.4 Azure Cosmos DB

- Account: `rideau-canal-cosmos-kaveh1`
- Database: `RideauCanalDB`
- Container: `SensorAggregations`
- Partition key: `/location`
- Document ID format: `{location}-{timestamp}`

Cosmos DB stores processed sensor readings and provides data to the dashboard REST API.

![Cosmos DB Data](screenshots/05-cosmos-db-data.png)

### 5.5 Azure Blob Storage

- Storage account: `rideaucanalstoragekaveh`
- Container: `historical-data`
- Path pattern: `aggregations/{date}/{time}`
- Data format: Line-separated JSON

Blob Storage provides historical archival of aggregated sensor readings.

![Historical Data Archive](screenshots/06-blob-storage-files.png)

### 5.6 Web Dashboard

The dashboard was developed using:

- Node.js
- Express.js
- Azure Cosmos DB SDK
- HTML
- CSS
- JavaScript
- Chart.js

Dashboard features include:

- Three location cards
- Color-coded safety indicators
- Current aggregated sensor readings
- Historical ice thickness charts
- Historical surface temperature charts
- Recent sensor readings table
- Automatic refresh every 30 seconds
- Manual refresh button
- Connection status and last refresh timestamp

### REST API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/health` | Check backend server status |
| GET | `/api/sensors` | Retrieve aggregated sensor readings |

[API Documentation](https://github.com/kaveh-kheir-abadi/rideau-canal-dashboard/blob/main/docs/api-documentation.md)

### 5.7 Azure App Service Deployment

The dashboard is deployed to Azure App Service using Node.js 24 LTS.

GitHub Actions automatically builds and deploys the application when changes are pushed to the main branch.

The deployment workflow uses a user-assigned managed identity with federated authentication.

Cosmos DB connection settings are configured through Azure App Service environment variables rather than hardcoded in the application.

![GitHub Actions CI/CD](screenshots/09-dashboard-actions.png)

## 6. Repository and Deployment Links

| Component | Link |
|---|---|
| Documentation | [GitHub Repository](https://github.com/kaveh-kheir-abadi/rideau-canal-monitoring) |
| Sensor Simulator | [GitHub Repository](https://github.com/kaveh-kheir-abadi/rideau-canal-sensor-simulation) |
| Web Dashboard | [GitHub Repository](https://github.com/kaveh-kheir-abadi/rideau-canal-dashboard) |
| Azure Deployment | [Live Dashboard](https://rideau-canal-dashboard-kaveh-a8hydtbfecetbvb7.belgiumcentral-01.azurewebsites.net) |

Additional submission links are available in [LINKS.md](LINKS.md).

## 7. Video Demonstration

The video demonstration covers:
[Watch the Final Project Video Demonstration](https://youtu.be/noeLI1t5prY)
- Project overview
- System architecture
- Sensor simulation
- Azure data ingestion and processing
- Cosmos DB and Blob Storage
- Live dashboard
- Code walkthrough
- Technical challenges and solutions

**Video Link:** https://youtu.be/noeLI1t5prY

## 8. Setup Instructions

### Prerequisites

- Microsoft Azure subscription
- Git and GitHub account
- Python
- Node.js and npm
- Visual Studio Code

### High-Level Setup

1. Create an Azure resource group.
2. Create Azure IoT Hub and register three devices.
3. Configure the Python sensor simulator with device connection strings.
4. Create Azure Cosmos DB and the required database and container.
5. Create Azure Storage and the historical data container.
6. Configure Azure Stream Analytics input, outputs, and query.
7. Start the Stream Analytics job.
8. Run the Python sensor simulator.
9. Configure and test the dashboard locally.
10. Deploy the dashboard to Azure App Service using GitHub Actions.
11. Verify that new aggregated sensor readings appear on the deployed dashboard.

### Detailed Setup Guides

- [Sensor Simulator Setup](https://github.com/kaveh-kheir-abadi/rideau-canal-sensor-simulation)
- [Dashboard Setup and Deployment](https://github.com/kaveh-kheir-abadi/rideau-canal-dashboard)

## 9. Results and Analysis

### 9.1 IoT Hub Telemetry

During an initial test, Azure IoT Hub recorded 225 telemetry messages.

The observed message rate was approximately 15 to 18 messages per minute across the three simulated devices.

![IoT Hub Metrics](screenshots/02-iot-hub-metrics.png)

### 9.2 Stream Analytics Processing

The Stream Analytics job successfully processed incoming sensor readings and generated aggregated results for each location.

The monitoring dashboard showed no errors or backlogged input events during the captured test.

![Stream Analytics Running](screenshots/04-stream-analytics-running.png)

### 9.3 Sample Aggregated Results

The following sample results were displayed on December 9, 2026, at 3:20 PM local time.

| Location | Average Ice Thickness | Average Surface Temperature | Readings | Safety Status |
|---|---:|---:|---:|---|
| Dow's Lake | 34.64 cm | -4.99°C | 29 | Safe |
| Fifth Avenue | 27.19 cm | -0.95°C | 29 | Caution |
| NAC | 21.52 cm | 1.37°C | 29 | Unsafe |

The results demonstrate that the aggregation and safety classification logic successfully distinguishes the three simulated conditions.

### 9.4 Local Dashboard

![Local Dashboard](screenshots/07-dashboard-local.png)

The dashboard was successfully tested in the local development environment.

![Historical Trends and Readings](screenshots/07b-dashboard-historical-table.png)


### 9.5 Azure Dashboard

The dashboard was successfully deployed to Azure App Service and retrieved aggregated sensor data from Cosmos DB.

Historical charts display sensor data from the last hour.

![Azure Dashboard](screenshots/08-dashboard-azure.png)

![Azure Dashboard Historical Charts](screenshots/08b-dashboard-azure-historical-table.png)

![Azure Dashboard Recent Sensor Readings](screenshots/08c-dashboard-azure-table.png)


### 9.6 System Performance Observations

- Sensor readings are generated approximately every 10 seconds.
- Stream Analytics produces aggregated results in five-minute windows.
- A complete window typically contains approximately 29 to 30 readings per location.
- The dashboard polls the REST API every 30 seconds.
- New aggregated readings were successfully displayed on the deployed dashboard.
- Cosmos DB and Blob Storage both received processed data.

The dashboard uses periodic polling rather than WebSockets. New aggregated results become available after each processing window, subject to processing and delivery delays.

## 10. Challenges and Solutions

| Challenge | Solution |
|---|---|
| Cosmos DB provisioning failed in the initial Azure region. | Created the Cosmos DB account in Belgium Central. |
| npm encountered file access problems in the Google Drive directory. | Moved the dashboard development repository to a local C drive directory. |
| The initial GitHub Actions workflow failed because the default npm test script returned an error. | Replaced the default script with JavaScript syntax checks and pushed the correction. |
| Sensitive connection information needed to be protected. | Used environment variables, `.env.example`, `.gitignore`, and Azure App Service application settings. |
| Azure resource usage needed to be controlled. | Used free-tier services where available and stopped the simulator and Stream Analytics job between testing sessions. |

## 11. AI Tools Disclosure

**Tool:** ChatGPT

**Purpose:**
- Generating Python, JavaScript, HTML, CSS, and SQL code
- Troubleshooting Azure configuration and deployment errors
- Preparing project documentation and the architecture diagram

**Extent:**

ChatGPT assisted with code generation, troubleshooting, and documentation.

I configured the Azure resources, implemented the suggested code in my development environment, executed the commands, tested the application, verified the results, captured screenshots, and managed the GitHub repositories.

The AI-generated code was reviewed, configured for my project environment, and tested throughout the implementation process.

## 12. References

- [Microsoft Azure IoT Hub Documentation](https://learn.microsoft.com/en-us/azure/iot-hub/)
- [Azure Stream Analytics Documentation](https://learn.microsoft.com/en-us/azure/stream-analytics/)
- [Azure Cosmos DB Documentation](https://learn.microsoft.com/en-us/azure/cosmos-db/)
- [Azure Blob Storage Documentation](https://learn.microsoft.com/en-us/azure/storage/blobs/)
- [Azure App Service Documentation](https://learn.microsoft.com/en-us/azure/app-service/)
- [Azure IoT SDK for Python](https://github.com/Azure/azure-iot-sdk-python)
- [Azure Cosmos DB JavaScript SDK](https://www.npmjs.com/package/@azure/cosmos)
- [Express.js](https://expressjs.com/)
- [Chart.js](https://www.chartjs.org/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Mermaid Live Editor](https://mermaid.live/)

---

**CST8916 Final Project - Fall 2026**

Algonquin College
