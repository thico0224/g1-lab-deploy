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
