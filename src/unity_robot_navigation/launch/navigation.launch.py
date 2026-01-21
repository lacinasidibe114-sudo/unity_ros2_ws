#!/usr/bin/env python3

from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, IncludeLaunchDescription
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch.conditions import IfCondition
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare
from launch.launch_description_sources import PythonLaunchDescriptionSource
from ament_index_python.packages import get_package_share_directory
import os


def generate_launch_description():
    # Packages
    nav2_bringup_dir = get_package_share_directory('nav2_bringup')
    pkg_unity_robot_nav = FindPackageShare('unity_robot_navigation')
    pkg_unity_robot_bringup = FindPackageShare('unity_robot_bringup')
    
    # Paths
    params_file = PathJoinSubstitution([
        pkg_unity_robot_nav,
        'config',
        'nav2_params.yaml'
    ])
    
    # Config RViz pour Nav2
    rviz_config_file = PathJoinSubstitution([
        pkg_unity_robot_bringup,
        'rviz',
        'nav2_view.rviz'
    ])
    
    # Launch arguments
    map_arg = DeclareLaunchArgument(
        'map',
        default_value='',
        description='Full path to map yaml file (e.g., /path/to/map.yaml)'
    )
    
    use_sim_time_arg = DeclareLaunchArgument(
        'use_sim_time',
        default_value='false',
        description='Use simulation time'
    )
    
    params_file_arg = DeclareLaunchArgument(
        'params_file',
        default_value=params_file,
        description='Full path to param file'
    )
    
    use_rviz_arg = DeclareLaunchArgument(
        'use_rviz',
        default_value='true',
        description='Whether to start RViz2'
    )
    
    # Include Nav2 bringup
    nav2_bringup = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            os.path.join(nav2_bringup_dir, 'launch', 'bringup_launch.py')
        ),
        launch_arguments={
            'map': LaunchConfiguration('map'),
            'use_sim_time': LaunchConfiguration('use_sim_time'),
            'params_file': LaunchConfiguration('params_file')
        }.items()
    )
    
    # RViz2 Node
    rviz_node = Node(
        package='rviz2',
        executable='rviz2',
        name='rviz2',
        arguments=['-d', rviz_config_file],
        condition=IfCondition(LaunchConfiguration('use_rviz')),
        output='screen'
    )
    
    return LaunchDescription([
        map_arg,
        use_sim_time_arg,
        params_file_arg,
        use_rviz_arg,
        nav2_bringup,
        rviz_node,
    ])
