# Complete ROS2 Utils Guide for Docker Environment

This guide covers all ROS2 utilities available in the Docker container and how to use them effectively.

## Core ROS2 Command Line Tools

### Node Management
```bash
# List all running nodes
ros2 node list

# Get node information
ros2 node info /node_name

# Kill a node
ros2 lifecycle set /node_name shutdown
```

### Topic Operations
```bash
# List all topics
ros2 topic list

# Show topic details
ros2 topic info /topic_name

# Echo topic messages
ros2 topic echo /topic_name

# Publish to topic
ros2 topic pub /topic_name std_msgs/msg/String "data: 'Hello World'"

# Show topic frequency
ros2 topic hz /topic_name

# Show topic bandwidth
ros2 topic bw /topic_name

# Record topics to bag
ros2 bag record /topic1 /topic2

# Play bag files
ros2 bag play bag_file.bag
```

### Service Operations
```bash
# List services
ros2 service list

# Get service type
ros2 service type /service_name

# Call a service
ros2 service call /service_name service_type "request_data"

# Find services by type
ros2 service find std_srvs/srv/Empty
```

### Parameter Management
```bash
# List all parameters
ros2 param list

# Get parameter value
ros2 param get /node_name parameter_name

# Set parameter value
ros2 param set /node_name parameter_name value

# Load parameters from file
ros2 param load /node_name params.yaml

# Save parameters to file
ros2 param dump /node_name --output params.yaml

# Delete parameter
ros2 param delete /node_name parameter_name
```

### Action Operations
```bash
# List actions
ros2 action list

# Get action info
ros2 action info /action_name

# Send action goal
ros2 action send_goal /action_name action_type "goal_data"
```

## Package Development Tools

### Package Creation and Management
```bash
# Create C++ package with dependencies
ros2 pkg create --build-type ament_cmake my_cpp_package \
  --dependencies rclcpp std_msgs geometry_msgs sensor_msgs tf2

# Create Python package
ros2 pkg create --build-type ament_python my_python_package \
  --dependencies rclpy std_msgs geometry_msgs

# List package dependencies
ros2 pkg dependencies my_package

# Create package with specific directory structure
ros2 pkg create --build-type ament_cmake my_package \
  --dependencies rclcpp \
  --node-name my_node
```

### Build System (Colcon)
```bash
# Build all packages
colcon build

# Build specific packages
colcon build --packages-select package1 package2

# Build with debug symbols
colcon build --cmake-args -DCMAKE_BUILD_TYPE=Debug

# Build with verbose output
colcon build --event-handlers console_direct+

# Build and continue on failure
colcon build --continue-on-error

# Parallel build (faster)
colcon build --parallel-workers 4

# Build specific packages and their dependencies
colcon build --packages-up-to my_package

# Clean build
rm -rf build install log
colcon build
```

### Testing Framework
```bash
# Run all tests
colcon test

# Run tests for specific packages
colcon test --packages-select my_package

# View test results
colcon test-result --verbose

# Run tests with coverage
colcon test --pytest-args --cov

# Run specific test
colcon test --packages-select my_package --ctest-args -R test_name
```

## Development and Debugging Tools

### Launch System
```bash
# Run launch file
ros2 launch my_package launch_file.py

# Launch with arguments
ros2 launch my_package launch_file.py param:=value

# List launch files in package
ros2 pkg list --packages-only | xargs -I {} find /opt/ros/humble/share/{} -name "*.launch.py" 2>/dev/null

# Debug launch file
ros2 launch my_package launch_file.py --debug
```

### Interface Tools
```bash
# List all message types
ros2 interface list msg

# Show message definition
ros2 interface show std_msgs/msg/String

# List service types
ros2 interface list srv

# List action types
ros2 interface list action

# Search for interfaces
ros2 interface package geometry_msgs
```

### Diagnostics and Monitoring
```bash
# Monitor system resources
ros2 run rqt_top rqt_top

# View computation graph
ros2 run rqt_graph rqt_graph

# Monitor topics
ros2 run rqt_topic rqt_topic

# Parameter configuration
ros2 run rqt_reconfigure rqt_reconfigure

# Console output
ros2 run rqt_console rqt_console

# Plot data
ros2 run rqt_plot rqt_plot
```

## Advanced Utilities

### Transform System (TF2)
```bash
# View transform tree
ros2 run tf2_tools view_frames

# Echo transform
ros2 run tf2_ros tf2_echo parent_frame child_frame

# Monitor TF
ros2 run tf2_tools tf2_monitor

# Static transform publisher
ros2 run tf2_ros static_transform_publisher 1 0 0 0 0 0 map base_link
```

### Security and Quality Tools
```bash
# Code style checking
ament_lint_cmake .
ament_cpplint src/
ament_flake8 src/
ament_pep257 src/

# Security scanning
ros2 security create_keystore demo_keystore
ros2 security create_enclave demo_keystore /my_robot

# Memory checking (if valgrind installed)
colcon build --cmake-args -DCMAKE_BUILD_TYPE=Debug
ros2 run --prefix 'valgrind --tool=memcheck --leak-check=full' my_package my_node
```

### Workspace Management
```bash
# Source workspace
source install/setup.bash

# Check workspace overlay
echo $AMENT_PREFIX_PATH

# List packages in workspace
colcon list

# Get package paths
ros2 pkg prefix my_package

# Package executables
ros2 pkg executables my_package
```

## Docker-Specific ROS2 Usage

### Multi-Container Setup
```bash
# Terminal 1: Start master container
docker-compose exec ros2-dev bash
ros2 run demo_package hello_world

# Terminal 2: Connect second container
docker-compose exec ros2-dev bash
ros2 topic echo /topic

# Terminal 3: Run tools
docker-compose exec ros2-dev bash
ros2 run rqt_graph rqt_graph
```

### GUI Applications in Docker
```bash
# Enable X11 forwarding (already configured in docker-compose)
export DISPLAY=:0

# Run RViz
ros2 run rviz2 rviz2

# Run RQT
rqt

# Run Gazebo (if installed)
gazebo
```

### Network Configuration
```bash
# Check ROS domain ID
echo $ROS_DOMAIN_ID

# Set custom domain
export ROS_DOMAIN_ID=42

# Check middleware
echo $RMW_IMPLEMENTATION

# List available middleware
ros2 doctor
```

## Custom Development Workflow

### 1. Package Development Cycle
```bash
# Enter container
docker-compose exec ros2-dev bash

# Create package
cd /ros2_ws/src
ros2 pkg create --build-type ament_cmake my_robot

# Edit code (from host or container)
# Host: edit files in ./src/my_robot/
# Container: vim /ros2_ws/src/my_robot/src/main.cpp

# Install dependencies
cd /ros2_ws
rosdep install --from-paths src --ignore-src -r -y

# Build
./build.sh

# Test
source install/setup.bash
ros2 run my_robot my_node
```

### 2. Debugging Workflow
```bash
# Build with debug symbols
colcon build --cmake-args -DCMAKE_BUILD_TYPE=Debug

# Run with GDB
ros2 run --prefix 'gdb --args' my_package my_node

# Run with logging
ros2 run my_package my_node --ros-args --log-level DEBUG

# Check for issues
ros2 doctor --report
```

### 3. Multi-Robot Simulation
```bash
# Terminal 1: Robot 1
export ROS_DOMAIN_ID=0
ros2 run my_package robot_node --ros-args -r __ns:=/robot1

# Terminal 2: Robot 2
export ROS_DOMAIN_ID=0
ros2 run my_package robot_node --ros-args -r __ns:=/robot2

# Terminal 3: Monitor
ros2 topic list
ros2 node list
```

## Performance and Optimization

### Build Optimization
```bash
# Release build for performance
colcon build --cmake-args -DCMAKE_BUILD_TYPE=Release

# Profile build time
time colcon build

# Parallel builds
colcon build --parallel-workers $(nproc)
```

### Runtime Optimization
```bash
# Set real-time priority
ros2 run my_package my_node --ros-args --enable-rosout-logs false

# Memory optimization
ros2 run my_package my_node --ros-args --log-level WARN

# Network optimization
export FASTRTPS_DEFAULT_PROFILES_FILE=/path/to/profile.xml
```

## Useful Aliases for Container

Add these to your container's `.bashrc`:
```bash
# Navigation
alias ws='cd /ros2_ws'
alias src='cd /ros2_ws/src'

# Build shortcuts
alias build='cd /ros2_ws && ./build.sh'
alias rebuild='cd /ros2_ws && rm -rf build install log && ./build.sh'
alias source_ws='source /ros2_ws/install/setup.bash'

# ROS shortcuts
alias rn='ros2 node list'
alias rt='ros2 topic list'
alias rs='ros2 service list'
alias rp='ros2 param list'

# Quick testing
alias echo_topic='ros2 topic echo'
alias pub_topic='ros2 topic pub'
alias call_service='ros2 service call'
```

This comprehensive guide covers all major ROS2 utilities available in your Docker environment!