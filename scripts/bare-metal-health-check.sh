#!/bin/bash
# Pre-Flight Bare-Metal Health Check
# Executes before hypervisor provisioning to catch thermal or hardware faults.

echo "Running Pre-Flight Hardware Validation..."

# 1. Check GPU Thermals via nvidia-smi
echo "Checking GPU Thermals..."
GPU_TEMP=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits | sort -nr | head -n1)
if [ "$GPU_TEMP" -gt 85 ]; then
    echo "FAILED: GPU Thermal Throttling detected ($GPU_TEMP C). Halting provisioning."
    exit 1
else
    echo "GPU Thermals normal (Max: $GPU_TEMP C)."
fi

# 2. Check NVMe Drive Health via NVMe-CLI
echo "Checking NVMe Health..."
NVME_CRITICAL=$(nvme smart-log /dev/nvme0n1 | grep "critical_warning" | awk '{print $4}')
if [ "$NVME_CRITICAL" -ne 0 ]; then
    echo "FAILED: NVMe Drive reports critical warning. Halting provisioning."
    exit 1
else
    echo "NVMe Health nominal."
fi

# 3. Future step: IPMI/Redfish chassis power state check
# ipmitool chassis status | grep "Power is on"

echo "All bare-metal hardware checks passed. Ready for KVM/K8s deployment."
exit 0
