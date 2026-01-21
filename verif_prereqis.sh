#!/bin/bash

# Script de Vérification Pré-Installation HospiBot
# Ce script vérifie que tous les prérequis sont en place

echo "=========================================="
echo "🔍 VÉRIFICATION PRÉ-INSTALLATION HOSPIBOT"
echo "=========================================="
echo ""

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Compteur d'erreurs
ERRORS=0

# 1. Vérifier ROS2
echo "1️⃣  Vérification de ROS2 Humble..."
if [ -f "/opt/ros/humble/setup.bash" ]; then
    source /opt/ros/humble/setup.bash
    ROS_VERSION=$(ros2 --version 2>&1 | head -n1)
    echo -e "${GREEN}✅ ROS2 trouvé : $ROS_VERSION${NC}"
else
    echo -e "${RED}❌ ROS2 Humble non trouvé dans /opt/ros/humble/${NC}"
    ERRORS=$((ERRORS + 1))
fi
echo ""

# 2. Vérifier Python3
echo "2️⃣  Vérification de Python3..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    echo -e "${GREEN}✅ Python3 trouvé : $PYTHON_VERSION${NC}"
else
    echo -e "${RED}❌ Python3 non trouvé${NC}"
    ERRORS=$((ERRORS + 1))
fi
echo ""

# 3. Vérifier pip3
echo "3️⃣  Vérification de pip3..."
if command -v pip3 &> /dev/null; then
    PIP_VERSION=$(pip3 --version)
    echo -e "${GREEN}✅ pip3 trouvé : $PIP_VERSION${NC}"
else
    echo -e "${RED}❌ pip3 non trouvé${NC}"
    echo -e "${YELLOW}   Installez-le avec : sudo apt install python3-pip${NC}"
    ERRORS=$((ERRORS + 1))
fi
echo ""

# 4. Vérifier colcon
echo "4️⃣  Vérification de colcon..."
if command -v colcon &> /dev/null; then
    echo -e "${GREEN}✅ colcon trouvé${NC}"
else
    echo -e "${RED}❌ colcon non trouvé${NC}"
    echo -e "${YELLOW}   Installez-le avec : sudo apt install python3-colcon-common-extensions${NC}"
    ERRORS=$((ERRORS + 1))
fi
echo ""

# 5. Vérifier le script d'installation
echo "5️⃣  Vérification du script d'installation..."
if [ -f "~/unity_ros2_ws/install_hospibot_complete.sh" ]; then
    echo -e "${GREEN}✅ Script d'installation trouvé${NC}"
    if [ -x "~/unity_ros2_ws/install_hospibot_complete.sh" ]; then
        echo -e "${GREEN}✅ Script exécutable${NC}"
    else
        echo -e "${YELLOW}⚠️  Script non exécutable (sera corrigé)${NC}"
    fi
else
    echo -e "${RED}❌ Script d'installation non trouvé${NC}"
    ERRORS=$((ERRORS + 1))
fi
echo ""

# 6. Vérifier l'espace disque
echo "6️⃣  Vérification de l'espace disque..."
AVAILABLE_SPACE=$(df -h ~ | awk 'NR==2 {print $4}')
echo -e "${GREEN}✅ Espace disponible : $AVAILABLE_SPACE${NC}"
echo ""

# Résumé
echo "=========================================="
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✅ TOUS LES PRÉREQUIS SONT SATISFAITS !${NC}"
    echo ""
    echo "Vous pouvez maintenant lancer l'installation :"
    echo "  cd ~/unity_ros2_ws"
    echo "  ./install_hospibot_complete.sh"
else
    echo -e "${RED}❌ $ERRORS ERREUR(S) DÉTECTÉE(S)${NC}"
    echo ""
    echo "Veuillez corriger les erreurs ci-dessus avant de continuer."
fi
echo "=========================================="
