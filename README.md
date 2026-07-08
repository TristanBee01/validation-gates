# validation-gates
Acceptance criteria for Bare-Metal AI Provisioning. Outlining of the steps a cluster must pass before launch or customer hand-off.
# Infrastructure Quality Gates & SLO Definitions

## Overview
This repository defines the strict Service Level Objectives (SLOs) and automated validation suites required before bare-metal compute and container orchestration services can be deployed to production. 

Treating infrastructure testability as a core feature is mandatory. This suite acts as "Customer Zero," executing synthetic AI workloads to catch silent hardware degradation, hypervisor misconfigurations, and network jitter before they impact enterprise clients.

## Validation Architecture
The validation framework is split into three layers:

1.  **Bare-Metal Sanity (Pre-Provisioning):** Scripts utilizing IPMI and `nvidia-smi` to verify hardware health, thermals, and PCIe lane saturation prior to the hypervisor taking control.
2.  **KVM / Orchestration Handoff:** Testing the structural integrity of the cluster lifecycle. Includes automated edge-case testing for the "Hibernation" state machine (validating the orchestrator's ability to safely snapshot a stopped VM's NVMe volume to S3 and wipe the physical drive).
3.  **Application-Layer Stress (Post-Provisioning):** Injecting synthetic loads mimicking heavy distributed training and high-throughput vLLM inference to validate Time-To-First-Token (TTFT) and multi-node parallel filesystem latency.

## Key Files
*   `slo-definitions.yml`: The hard performance thresholds (e.g., "KVM Provisioning < 5m", "Storage Read > 3GB/s") that act as the binary Go/No-Go gates for deployment.
*   `scripts/bare-metal-health-check.sh`: Automated node interrogation protocols.
