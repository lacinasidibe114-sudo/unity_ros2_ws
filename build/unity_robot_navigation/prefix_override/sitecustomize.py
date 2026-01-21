import sys
if sys.prefix == '/usr':
    sys.real_prefix = sys.prefix
    sys.prefix = sys.exec_prefix = '/home/lacina/unity_ros2_ws/install/unity_robot_navigation'
