#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "================================================================================"
echo -e "${BLUE}🔍 VÉRIFICATION TOPICS ROS2 - UNITY ↔ HOSPIBOT${NC}"
echo "================================================================================"
echo ""

echo -e "${YELLOW}Topics requis pour HospiBot :${NC}"
echo ""

required_topics=(
    "/diff_cont/cmd_vel_unstamped"
    "/odom"
    "/scan"
    "/tf"
)

echo "Vérification des topics actifs..."
echo ""

all_ok=true

for topic in "${required_topics[@]}"; do
    if ros2 topic list | grep -q "^$topic$"; then
        echo -e "${GREEN}✓${NC} $topic"
    else
        echo -e "${RED}✗${NC} $topic ${RED}(MANQUANT)${NC}"
        all_ok=false
    fi
done

echo ""

if $all_ok; then
    echo -e "${GREEN}✅ Tous les topics sont présents !${NC}"
    echo ""
    echo "Vous pouvez lancer l'interface web :"
    echo -e "${BLUE}./launch_hospibot.sh${NC}"
else
    echo -e "${RED}❌ Certains topics manquent !${NC}"
    echo ""
    echo "Vérifiez :"
    echo "1. Unity est en mode Play ▶️"
    echo "2. Les scripts ROS2 sont attachés au Robot"
    echo "3. ROS2 For Unity est initialisé"
fi

echo ""
echo "================================================================================"
