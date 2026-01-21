#!/usr/bin/env python3
"""
Main launch file for Unity Robot
Launches RViz2 with pre-configured settings
"""

from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch.conditions import IfCondition
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    # Package directory
    pkg_unity_robot_bringup = FindPackageShare('unity_robot_bringup')
    
    # Config file path
    rviz_config_file = PathJoinSubstitution([
        pkg_unity_robot_bringup,
        'rviz',
        'unity_robot.rviz'
    ])
    
    # Launch arguments
    use_rviz_arg = DeclareLaunchArgument(
        'use_rviz',
        default_value='true',
        description='Whether to start RViz2'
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
        use_rviz_arg,
        rviz_node,
    ])
