# Unitree G1 Lab Deploy

Minimal deploy package for Unitree G1 29DoF keyboard-controlled real-machine testing.

Included:
- G1 29DoF C++ deploy controller
- Velocity balance policy
- Two short closed-loop mimic policies: Dance102 and Gangnam
- Keyboard FSM controls
- ONNX Runtime runtime used by the controller

This package is for deployment/testing, not training.

## Safety First

First real-machine run should not start with dancing.

Recommended first test:
1. Put G1 on a safety harness. Feet may touch the ground; harness should still be able to catch the robot.
2. Start the controller.
3. Press F for FixStand.
4. Wait 5-10 seconds.
5. Press V for Velocity balance.
6. Wait 10-20 seconds.
7. Press B back to Passive.

Only after that succeeds should you try M for the short dance.

## Keyboard Controls

Focus the terminal running g1_ctrl.

- F: FixStand preparation pose
- V: Velocity balance policy
- M: Mimic_Dance_102, about 21 s, returns to Velocity
- N: Mimic_Gangnam_Style, about 20 s, returns to Velocity
- B: Passive / damping safety state

In Velocity:

- W/S: forward/backward velocity command
- A/D: lateral velocity command
- Q/E: yaw velocity command

For first dance tests, do not press velocity keys.

## Build On Lab Computer

Install prerequisites first. On Ubuntu:

```bash
sudo apt update
sudo apt install -y build-essential cmake libyaml-cpp-dev libboost-program-options-dev libeigen3-dev libspdlog-dev libfmt-dev git
```

Install or build Unitree SDK2, then set UNITREE_SDK2_ROOT to its install prefix. Example:

```bash
export UNITREE_SDK2_ROOT=/usr/local
```

If you use a conda environment for yaml-cpp, boost, etc., activate it before building. The build script uses $CONDA_PREFIX when present.

Then build:

```bash
./scripts/build_g1_ctrl.sh
```

## Connect To Real G1

1. Connect the lab computer to G1 by Ethernet.
2. Find your Ethernet interface:

```bash
ip -o link show
ip -o -4 addr show
```

The interface should show LOWER_UP. Common names: eth0, eno1, enp...

3. Make sure the G1-side low-level control channel is not already occupied by another controller.

4. Start:

```bash
cd deploy/robots/g1_29dof/build
./g1_ctrl --network <your_ethernet_interface>
```

Example:

```bash
./g1_ctrl --network eno1
```

The terminal should print Connected to robot before you press any control key.

If it prints that another process is using lowcmd, stop and close the other controller first.

## WiFi Control Option

WiFi can be used, but Ethernet is still the safer choice for real-machine low-level control and dancing.

Recommended hybrid setup:

```text
Operator laptop --WiFi/SSH--> lab Linux computer --short Ethernet--> G1
```

This keeps the low-level robot control on a short cable while still allowing remote operation over WiFi.

If you still want to run the controller directly through WiFi, make sure the robot and Linux computer are on the same reachable network. The WiFi router must not block client-to-client traffic or DDS/multicast traffic.

Find the WiFi interface:

```bash
iw dev | awk '$1=="Interface"{print $2}'
ip -o -4 addr show
```

Common WiFi interface names look like `wlan0`, `wlp2s0`, or `wlo1`.

Run with the WiFi interface:

```bash
./scripts/run_g1_real.sh <wifi_interface>
```

Example:

```bash
./scripts/run_g1_real.sh wlp2s0
```

Or directly:

```bash
cd deploy/robots/g1_29dof/build
./g1_ctrl --network wlp2s0
```

For WiFi, do not start with dancing. First test only:

```text
F -> wait -> V -> wait -> B
```

If there is visible delay, packet loss, disconnects, or the robot feels unstable, stop and switch back to Ethernet before trying M or N.

## First Real-Machine Sequence

Do this before any dance:

```text
Harness on, feet near/at ground
Start ./g1_ctrl --network <iface>
F -> wait -> V -> wait -> B
```

If stable, second run:

```text
F -> V -> wait 10 s -> loosen harness so it catches but does not lift -> M -> automatic return to Velocity -> B
```
