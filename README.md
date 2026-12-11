# Masquerade: Identity and Traffic Simulator

The **Masquerade Orchestrator** is a standalone, client-server network traffic generator and active identity simulation platform designed for physical and virtual test labs. It coordinates multi-host device emulation, 802.1X/Dot1x identity rotation, and realistic enterprise/IoT application traffic across Linux (Raspberry Pi) and Windows endpoints.

The orchestrator is **platform-agnostic** and operates independently. The network traffic, DHCP fingerprints, and identity telemetry it generates can be consumed, profiled, and verified by any network security tool, NAC (such as Cisco ISE), SIEM, NDR sensor (e.g. Zeek, Suricata), NetFlow collector, firewall policy engine, or network analytics system.

---

## Key Use Cases

* **Realistic Traffic & Behavioral Simulation:** Simulates varied department workflows (Sales, Engineering, Finance, IT) and IoT/OT device communications with dynamic pacing, behavioral decay, and cohort drift.
* **Continuous Identity Rotation:** Automatically cycles 802.1X user credentials and MAC Authentication Bypass (MAB) device profiles on runner nodes to simulate hundreds of unique endpoints using a small physical footprint.
* **NAC & Profiling Validation:** Emulates realistic hardware vendors (Dell, HP, Apple, Siemens, Moxa OUIs), DHCP Option 60 Vendor Class IDs, and HTTP User-Agents to trigger device profiling rules in systems like Cisco ISE.
* **Segmentation & Firewall Policy Auditing:** Generates targeted allow/deny matrix test cases across segmented VLANs to validate that firewalls and access control policies enforce expected boundaries.
* **Analytics & Pipeline Stress Testing:** Builds high-density endpoint populations and telemetry volume to test clustering, grouping, and baseline learning pipelines in network analytics tools.

---

## Architecture Overview

The Orchestrator uses a **pull-based (client/server) agent model**, requiring no inbound SSH or firewall openings on runner nodes:

```mermaid
graph TD
    subgraph "Orchestrator Host (Server)"
        DB[(masquerade.db)]
        Web[orchestrator_web.py]
        Engine[LabOrchestrator]
    end

    subgraph "Physical Pi Runners (Agents)"
        Agent1[runner_agent.py]
        Agent2[runner_agent.py]
    end

    subgraph "Windows PC Runners (Agents)"
        WinAgent1[windows_runner_agent.ps1]
    end

    Agent1 -- Polls GET /api/runner/assignment --> Web
    Agent2 -- Polls GET /api/runner/assignment --> Web
    WinAgent1 -- Polls GET /api/runner/assignment --> Web
    
    Web <--> DB
    Engine <--> DB
```

* **No Inbound SSH Required:** Runner hosts run local agents that poll the central Orchestrator HTTP API (`/api/runner/assignment/<runner_id>`) for identity assignments, download connection details, run simulated user traffic, and report back status.
* **Database Source of Truth:** All configurations (runners, identities, services, connectivity policies, health profiles) are stored in a centralized SQLite database (`masquerade.db`).
* **Active Directory Integration:** Supports querying and importing AD user lists directly into the orchestrator database via LDAP.

---

## Core Features

1. **Interactive Web Dashboard:**
   - Real-time status tracking of all runners, active user sessions, and simulated device states.
   - Comprehensive configuration panels to manage runners, services, and network access policies.
   - Interactive Active Directory browser to search and import lab identities.
2. **Runner Provisioning & Automation:**
   - Automatic WiFi and 802.1X supplicant configurations on Pi agents using NetworkManager (`nmcli`).
   - Windows Agent PowerShell client with built-in watchdog loops for enterprise PC emulation.
3. **Identity Realism Engine:**
   - Alternates runner MAC addresses to mimic physical hardware swaps (using custom vendor OUIs for Dell, HP, Apple, Siemens, Moxa, etc.).
   - Modifies DHCP Options (Option 60 Vendor Class) and HTTP User-Agents dynamically to trigger network device profiling.
   - Randomizes session durations and traffic pacing (min/max sleeps) based on defined role behaviors (e.g. Sales, Finance, IT, OT).
4. **Preflight Auditing & Automated Recovery:**
   - Verifies system services, interfaces, routing tables, and default gateways on each runner before campaigns start.
   - Background controller checks for offline agents, hung sessions, or network failures, triggering automated remediations (e.g. restarting services, cycling interfaces).
5. **Policy Verification & Traffic Generation:**
   - Queries CMDB / policy APIs and compares active runner sessions against expected policy configurations.
   - Validates allow/deny rules (firewall checks) by instructing runners to attempt connections to target services and reporting the outcomes.

---

## Repository Structure

* [orchestrator_web.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/orchestrator_web.py): The Flask web application containing the dashboard UI and API endpoints.
* [lab_orchestrator.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/lab_orchestrator.py): The main background engine managing campaigns, assignments, and active identity pools.
* [db.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/db.py): SQLite database manager and migration script wrapper.
* [runner_agent.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/runner_agent.py): The polling agent script running as a systemd service on Pi runners.
* [auto_lab_runner.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/auto_lab_runner.py): The execution script spawned by the agent to perform DHCP spoofing, HTTP emulation, and traffic generation.
* [runner_health_controller.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/runner_health_controller.py): Background process monitoring runner telemetry and applying automated recovery.
* [runner_audit.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/runner_audit.py) / [runner_remediate.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/runner_remediate.py): Scripts performing preflight audits and SSH-based runner recoveries.
* [launch_presets.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/launch_presets.py): Hardcoded list of launch campaigns (e.g., Quick start, population campaigns, department groupings).
* [ad_connector.py](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/ad_connector.py): LDAP interface to query and import users from Active Directory.
* [templates/](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/templates/) / [static/](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/static/): Dashboard HTML templates and stylesheet/JavaScript assets.
* [tools/](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/tools/): Scripts for DB migrations and diagnostic tools.
* [windows-installer/](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/windows-installer/): Windows PowerShell agent scripts and installer configuration.

---

## Detailed Documentation

Please refer to the following guides in the [docs/](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/docs/) directory for detailed setup and usage information:

* **[Quick Start Guide](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/docs/QUICK_START.md):** Step-by-step instructions to get the orchestrator dashboard running and launch your first campaign.
* **[Deployment Guide](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/docs/DEPLOYMENT_GUIDE.md):** Manual deployment steps for the Orchestrator server and both Pi and Windows runner agents.
* **[Runner Preflight & Audits](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/docs/RUNNER_PREFLIGHT_AUDIT.md):** Details on runner health checks, interface overrides, and resolving network connection failures.
* **[Launch Sessions](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/docs/LAUNCH_SESSION.md):** How the campaign presets, concurrency limits, and rotation settings coordinate runner behaviors.
* **[Peer Connectivity Verification](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/docs/PEER_CONNECTIVITY_PLAN.md):** Overview of connectivity policies and how firewall rules are audited using test matrices.
* **[Lab Master Plan](file:///Users/stevengerhart/workspace/github/dentroio/orchestrator/docs/LAB_MASTER_PLAN.md):** Details of the physical layout, subnet assignments, and VLAN topologies of the network lab.
