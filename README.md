# ROS2 Humble Docker Demo

This is the template for setting up and using ROS2 Humble in a Docker container. This template is required by all UWRobotics software project.

## Project Structure
```
docker_demo/
├── Dockerfile              # Docker image definition
├── docker-compose.yml      # Container orchestration
├── docker-entrypoint.sh    # Container startup script
├── build.sh                # Build script for ROS2 workspace
├── src/                    # ROS2 source code
│   └── demo_package/       # Demo ROS2 package
│       ├── package.xml     # Package metadata
│       ├── CMakeLists.txt  # Build configuration
│       └── src/
│           └── hello_world.cpp  # Demo C++ node
└── README.md               # This file
```

## Complete Pipeline

### 1. Development Workflow Pipeline

```
Local Development → Docker Build → Container Run → ROS2 Build → Test → Deploy
```

### 2. How to Create ROS2 Projects in Docker

#### Method 1: Using Docker Compose (Recommended)

**Step 1: Build and Run Container**
```bash
cd /home/yuchen/codespace/docker_demo

docker compose build

# Build the Docker image and start container
docker compose up -d

# Enter the container
docker compose exec ros2-dev bash
```

**Step 2: Create New ROS2 Package Inside Container**
```bash
# Inside container - create new package
cd /ros2_ws/src
ros2 pkg create --build-type ament_cmake my_cpp_package \
   --dependencies rclcpp std_msgs \
   --license MIT

# Or create Python package
ros2 pkg create --build-type ament_python my_python_package \
   --dependencies rclpy std_msgs \
   --license MIT
```

**Step 3: Build and Test**
```bash
# Build the workspace
cd /ros2_ws
./build.sh

# Source the workspace
source install/setup.bash

# Run the demo node
ros2 run demo_package hello_world
```

#### Method 2: Direct Docker Commands

**Build Image:**
```bash
cd /home/yuchen/codespace/docker_demo
docker build -t ros2-humble-demo .
```

**Run Container:**
```bash
docker run -it --rm \
  --name ros2_container \
  -v $(pwd)/src:/ros2_ws/src:rw \
  -v $(pwd)/build:/ros2_ws/build:rw \
  -v $(pwd)/install:/ros2_ws/install:rw \
  --net=host \
  ros2-humble-demo
```

### 3. ROS2 Development Utils Available in Container

#### Package Creation
```bash
# C++ package
ros2 pkg create --build-type ament_cmake package_name --dependencies rclcpp std_msgs geometry_msgs

# Python package
ros2 pkg create --build-type ament_python package_name --dependencies rclpy std_msgs

# Generating executable packages
ros2 pkg create --build-type ament_cmake --license Apache-2.0 --node-name my_node my_package
```

#### Building and Dependencies
```bash
# Install dependencies
rosdep install --from-paths src --ignore-src -r -y

# Build specific packages
colcon build --packages-select package_name

# Build with debug info
colcon build --cmake-args -DCMAKE_BUILD_TYPE=Debug
```

#### Testing and Quality
```bash
# Run tests
colcon test --packages-select package_name

# View test results
colcon test-result --verbose

# Lint code
ament_lint_auto package_name
```

#### Runtime Tools
```bash
# List nodes
ros2 node list

# Check topics
ros2 topic list
ros2 topic echo /topic_name

# Launch files
ros2 launch package_name launch_file.py

# Parameter management
ros2 param list
ros2 param get /node_name parameter_name
```

## Quick Start

1. **Clone and setup (automatic user detection):**
   ```bash
   git clone <this-repo>
   cd docker_demo
   ./setup.sh
   ```

2. **Start the development environment:**
   ```bash
   docker-compose up -d
   ```

3. **Enter the container:**
   ```bash
   docker-compose exec ros2-dev bash
   ```

4. **Build and test your ROS2 packages:**
   ```bash
   # Inside the container
   cd /ros2_ws
   ./build.sh

   # Source the workspace
   source install/setup.bash

   # Run the demo executable
   ros2 run hello_world test_exec
   ```

5. **Access files from VS Code:**
   - All files in `build/`, `install/`, and `log/` have correct ownership
   - Open the project in VS Code without permission issues
   - Edit source files in `src/` normally

## Building and Development Workflow

### Inside the Container:
```bash
# Build all packages
cd /ros2_ws && ./build.sh

# Build specific package
cd /ros2_ws && colcon build --packages-select package_name

# Clean build (if needed)
cd /ros2_ws && rm -rf build install log && ./build.sh

# Run executables
source install/setup.bash
ros2 run hello_world test_exec
```

### On Host System:
- Edit code in `src/` using VS Code or any editor
- View build artifacts in `build/`, `install/`, `log/`
- All files maintain proper user ownership
- No sudo needed for file access

## User Permissions Setup

This project automatically handles user permissions so that files created inside the Docker container have the correct ownership on your host system.

**How it works:**
- `setup.sh` detects your current user ID and group ID
- Creates a `.env` file with your user information
- Docker builds the container with your user credentials
- All files created maintain proper ownership for VS Code and other tools

**Works on any machine/user** - no hardcoded values!

4. **Build and run demo:**
   ```bash
   cd /ros2_ws
   ./build.sh
   source install/setup.bash
   ros2 run demo_package hello_world
   ```

5. **Test communication (in another terminal):**
   ```bash
   docker-compose exec ros2-dev bash
   source /ros2_ws/install/setup.bash
   ros2 topic echo /topic
   ```

## Creating Your Own Packages

1. **Enter container and navigate to src:**
   ```bash
   docker-compose exec ros2-dev bash
   cd /ros2_ws/src
   ```

2. **Create package:**
   ```bash
   ros2 pkg create --build-type ament_cmake my_robot_package \
     --dependencies rclcpp std_msgs sensor_msgs geometry_msgs
   ```

3. **Edit your code** (files are mounted, so you can edit from host)

4. **Build and test:**
   ```bash
   cd /ros2_ws
   ./build.sh
   source install/setup.bash
   ros2 run my_robot_package my_node
   ```

## Stopping the Environment

```bash
# Stop container
docker-compose down

# Remove everything including volumes
docker-compose down -v
```

## Features

- ✅ ROS2 Humble Desktop Full
- ✅ Persistent workspace (mounted volumes)
- ✅ GUI support (X11 forwarding)
- ✅ All ROS2 development tools
- ✅ Automatic environment sourcing
- ✅ Easy package creation and building