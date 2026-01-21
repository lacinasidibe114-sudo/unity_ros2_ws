#!/bin/bash

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "================================================================================"
echo -e "${BLUE}🏥 LANCEMENT HOSPIBOT WEB INTERFACE${NC}"
echo "================================================================================"
echo ""

if [ -z "$ROS_WS" ]; then
    ROS_WS="$HOME/unity_ros2_ws"
fi

echo -e "${YELLOW}📦 Source du workspace...${NC}"
source "$ROS_WS/install/setup.bash"

echo ""
echo -e "${YELLOW}⚠️  VÉRIFICATIONS AVANT LANCEMENT :${NC}"
echo ""
echo "1. Unity est lancé et en mode Play ▶️  ?"
echo "2. Les scripts ROS2 sont attachés au robot ?"
echo "3. ROS2 For Unity est configuré (DDS, Domain 0) ?"
echo ""
read -p "Tout est prêt ? (o/n) " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Oo]$ ]]; then
    echo -e "${YELLOW}Préparez Unity d'abord !${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}🚀 Lancement de l'interface web HospiBot...${NC}"
echo ""

ros2 run hospibot_interface web_interface
