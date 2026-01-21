#!/bin/bash

# ================================================================
# 🚀 INSTALLATION COMPLÈTE HOSPIBOT + UNITY
# Script automatique d'installation
# ================================================================

set -e

echo "================================================================================"
echo "🏥 INSTALLATION HOSPIBOT INTERFACE WEB + UNITY-ROS2"
echo "================================================================================"
echo ""

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ================================================================
# ÉTAPE 1 : VÉRIFICATIONS
# ================================================================

echo -e "${BLUE}📋 Étape 1/7 : Vérifications préalables...${NC}"

# ROS2
if ! command -v ros2 &> /dev/null; then
    echo -e "${RED}❌ ROS2 non installé !${NC}"
    exit 1
fi
echo -e "${GREEN}✓${NC} ROS2 détecté"

# Python3 et pip
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python3 non installé !${NC}"
    exit 1
fi
echo -e "${GREEN}✓${NC} Python3 détecté"

# Workspace
if [ -z "$ROS_WS" ]; then
    ROS_WS="$HOME/unity_ros2_ws"
fi

if [ ! -d "$ROS_WS/src" ]; then
    echo -e "${YELLOW}⚠${NC}  Création du workspace : $ROS_WS"
    mkdir -p "$ROS_WS/src"
fi
echo -e "${GREEN}✓${NC} Workspace : $ROS_WS"

echo ""

# ================================================================
# ÉTAPE 2 : DÉPENDANCES
# ================================================================

echo -e "${BLUE}📦 Étape 2/7 : Installation des dépendances...${NC}"

echo "Installation de Flask et Flask-CORS..."
pip3 install flask flask-cors --break-system-packages 2>/dev/null || pip3 install flask flask-cors

echo -e "${GREEN}✓${NC} Flask et Flask-CORS installés"

echo ""

# ================================================================
# ÉTAPE 3 : CRÉATION DU PACKAGE
# ================================================================

echo -e "${BLUE}📁 Étape 3/7 : Création du package hospibot_interface...${NC}"

cd "$ROS_WS/src"

if [ -d "hospibot_interface" ]; then
    echo -e "${YELLOW}⚠${NC}  Package existe, recréation..."
    rm -rf hospibot_interface
fi

ros2 pkg create --build-type ament_python hospibot_interface \
  --dependencies rclpy geometry_msgs nav_msgs sensor_msgs nav2_msgs action_msgs std_msgs

echo -e "${GREEN}✓${NC} Package créé"

cd hospibot_interface

# ================================================================
# ÉTAPE 4 : CONFIGURATION PACKAGE
# ================================================================

echo -e "${BLUE}⚙️  Étape 4/7 : Configuration du package...${NC}"

# setup.py
cat > setup.py << 'SETUP_EOF'
from setuptools import setup

package_name = 'hospibot_interface'

setup(
    name=package_name,
    version='1.0.0',
    packages=[package_name],
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='HospiBot Team',
    maintainer_email='hospibot@example.com',
    description='Interface Web HospiBot pour Unity-ROS2',
    license='Apache License 2.0',
    tests_require=['pytest'],
    entry_points={
        'console_scripts': [
            'web_interface = hospibot_interface.hospibot_web:main',
        ],
    },
)
SETUP_EOF

# setup.cfg
cat > setup.cfg << 'CFG_EOF'
[develop]
script_dir=$base/lib/hospibot_interface
[install]
install_scripts=$base/lib/hospibot_interface
CFG_EOF

echo -e "${GREEN}✓${NC} Fichiers de configuration créés"

# ================================================================
# ÉTAPE 5 : ATTENTE DU CODE PYTHON
# ================================================================

echo ""
echo -e "${YELLOW}📝 ÉTAPE IMPORTANTE :${NC}"
echo ""
echo "Vous devez maintenant copier le code Python de l'interface web dans :"
echo -e "${BLUE}$ROS_WS/src/hospibot_interface/hospibot_interface/hospibot_web.py${NC}"
echo ""
echo "Le fichier doit contenir le code complet de l'interface HospiBot."
echo ""
read -p "Appuyez sur Entrée quand vous avez copié hospibot_web.py..."

if [ ! -f "hospibot_interface/hospibot_web.py" ]; then
    echo -e "${RED}❌ Fichier hospibot_web.py non trouvé !${NC}"
    echo "Veuillez créer le fichier et relancer le script."
    exit 1
fi

echo -e "${GREEN}✓${NC} hospibot_web.py détecté"

# ================================================================
# ÉTAPE 6 : COMPILATION
# ================================================================

echo ""
echo -e "${BLUE}🔨 Étape 5/7 : Compilation du package...${NC}"

cd "$ROS_WS"
colcon build --packages-select hospibot_interface

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Compilation réussie"
else
    echo -e "${RED}❌ Erreur de compilation${NC}"
    exit 1
fi

source "$ROS_WS/install/setup.bash"

# ================================================================
# ÉTAPE 7 : SCRIPTS DE LANCEMENT
# ================================================================

echo ""
echo -e "${BLUE}📄 Étape 6/7 : Création des scripts de lancement...${NC}"

# Script lancement interface
cat > "$ROS_WS/launch_hospibot.sh" << 'LAUNCH_EOF'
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
LAUNCH_EOF

chmod +x "$ROS_WS/launch_hospibot.sh"

# Script complet avec check topics
cat > "$ROS_WS/check_topics.sh" << 'CHECK_EOF'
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
CHECK_EOF

chmod +x "$ROS_WS/check_topics.sh"

echo -e "${GREEN}✓${NC} Scripts créés :"
echo "   - $ROS_WS/launch_hospibot.sh"
echo "   - $ROS_WS/check_topics.sh"

# ================================================================
# ÉTAPE 8 : DOCUMENTATION
# ================================================================

echo ""
echo -e "${BLUE}📖 Étape 7/7 : Création de la documentation...${NC}"

cat > "$ROS_WS/INTEGRATION_UNITY_HOSPIBOT.md" << 'DOC_EOF'
# 🏥 HospiBot + Unity - Guide d'Intégration

## 🎯 Vue d'Ensemble

Ce projet intègre :
- **Unity** : Simulation 3D du robot avec physique
- **ROS2 For Unity** : Communication ROS2 depuis Unity
- **HospiBot Interface Web** : Contrôle via navigateur

## 🚀 Lancement Rapide

### Terminal 1 - Unity
```bash
# Ouvrir Unity
# Charger votre scène
# Play ▶️
```

### Terminal 2 - Vérification Topics
```bash
cd ~/unity_ros2_ws
./check_topics.sh
```

### Terminal 3 - Interface Web
```bash
cd ~/unity_ros2_ws
./launch_hospibot.sh
```

### Navigateur
```
http://localhost:5000
```

## 📋 Topics ROS2 Requis

| Topic | Type | Description | Unity Script |
|-------|------|-------------|--------------|
| `/diff_cont/cmd_vel_unstamped` | Twist | Commandes vitesse | ROS2CmdVelSubscriber.cs |
| `/odom` | Odometry | Position robot | ROS2OdometryPublisher.cs |
| `/scan` | LaserScan | Données LiDAR | ROS2LaserScanPublisher.cs |
| `/tf` | TFMessage | Transformations | ROS2TFPublisher.cs |

## ⚙️ Configuration Unity

### Hiérarchie Recommandée

```
SampleScene
├── Robot                              # GameObject principal
│   ├── Scripts (Components)
│   │   ├── DifferentialDriveRobot.cs
│   │   ├── ROS2CmdVelSubscriber.cs
│   │   ├── ROS2OdometryPublisher.cs
│   │   └── ROS2TFPublisher.cs
│   │
│   └── LidarSensor                   # Enfant du Robot
│       ├── Lidar2D.cs
│       └── ROS2LaserScanPublisher.cs
│
├── Plane                             # Sol
├── Cube (1-4)                        # Obstacles
└── ROS2UnityManager                  # Optionnel
```

### Configuration Robot

**Rigidbody** :
- Mass: 50
- Drag: 0.5
- Angular Drag: 2.0
- Use Gravity: ✓

**ROS2CmdVelSubscriber.cs** :
```csharp
private string topicName = "/diff_cont/cmd_vel_unstamped";
```

**ROS2OdometryPublisher.cs** :
```csharp
private string topicName = "/odom";
private string frameId = "odom";
private string childFrameId = "base_link";
```

**ROS2LaserScanPublisher.cs** :
```csharp
private string topicName = "/scan";
private string frameId = "laser_frame";
```

### ROS2 For Unity Settings

1. Menu : `Robotics` → `ROS Settings`
2. Configuration :
   - **Protocol** : DDS
   - **Domain ID** : 0
   - **ROS2 Distro** : Humble

## 🎮 Utilisation Interface Web

### Mode Utilisateur

1. Ouvrir http://localhost:5000
2. Sélectionner "Utilisateur"
3. Entrer votre nom
4. Choisir une destination (Réception, Urgences, etc.)
5. Cliquer "Appeler le robot"
6. Suivre la progression en temps réel

### Mode Administrateur

**Login** : `admin` / `admin123`

**Fonctionnalités** :
- 🎮 Contrôle manuel (W A S D ou flèches)
- 🗺️ Carte 2D temps réel
- 📍 Waypoints cliquables
- 📊 Métriques (position, vitesse, orientation)
- 📡 Visualisation LiDAR
- 🧭 Navigation Nav2

## 🔍 Vérification Fonctionnement

### Test 1 : Topics Actifs

```bash
ros2 topic list

# Devrait afficher :
# /diff_cont/cmd_vel_unstamped
# /odom
# /scan
# /tf
```

### Test 2 : Messages ROS2

```bash
# Voir la position du robot
ros2 topic echo /odom

# Voir le LiDAR
ros2 topic echo /scan --no-arr

# Voir les commandes
ros2 topic echo /diff_cont/cmd_vel_unstamped
```

### Test 3 : Contrôle depuis l'Interface

1. Lancer l'interface web
2. Mode Admin → Contrôle manuel
3. Appuyer sur les flèches
4. Observer le robot bouger dans Unity

## 🐛 Dépannage

### Robot ne bouge pas

**Causes** :
- Topic cmd_vel incorrect
- Unity pas en Play
- ROS2 For Unity non initialisé

**Solution** :
```bash
# Vérifier les topics
./check_topics.sh

# Dans Unity, vérifier :
# - Play ▶️ activé
# - Console sans erreurs
# - ROS Settings configuré
```

### Pas de données LiDAR

**Causes** :
- Lidar2D.cs non attaché
- Topic scan incorrect

**Solution** :
```bash
# Tester manuellement
ros2 topic echo /scan --no-arr

# Dans Unity :
# - Vérifier LidarSensor GameObject existe
# - Vérifier scripts attachés
# - Vérifier paramètres Lidar (360 rays, 10m range)
```

### Interface web ne se lance pas

**Causes** :
- Flask non installé
- Port 5000 occupé

**Solution** :
```bash
# Réinstaller Flask
pip3 install flask flask-cors --break-system-packages

# Vérifier port
sudo lsof -i :5000

# Tuer processus si nécessaire
kill -9 <PID>
```

### Topics manquants

**Solution** :
1. Vérifier Unity en Play
2. Vérifier scripts attachés au Robot
3. Vérifier ROS2 For Unity initialisé
4. Redémarrer Unity si nécessaire

## 📊 Architecture Système

```
┌─────────────────────────────────────────────────┐
│           NAVIGATEUR WEB                         │
│         http://localhost:5000                    │
│  ┌────────────┐  ┌────────────┐  ┌───────────┐ │
│  │ Mode User  │  │ Mode Admin │  │  Carte 2D │ │
│  └────────────┘  └────────────┘  └───────────┘ │
└──────────────┬──────────────────────────────────┘
               │ HTTP/WebSocket
               │
┌──────────────▼──────────────────────────────────┐
│        HOSPIBOT WEB INTERFACE (Flask)           │
│            hospibot_web.py                      │
│  • Publie /diff_cont/cmd_vel_unstamped          │
│  • Subscribe /odom, /scan, /tf                  │
│  • Gère destinations hospitalières              │
└──────────────┬──────────────────────────────────┘
               │ ROS2 Topics (DDS)
               │
┌──────────────▼──────────────────────────────────┐
│         UNITY + ROS2 FOR UNITY                  │
│  ┌───────────────────────────────────────────┐  │
│  │ Robot GameObject                          │  │
│  │ • DifferentialDriveRobot.cs               │  │
│  │ • ROS2CmdVelSubscriber.cs                 │  │
│  │ • ROS2OdometryPublisher.cs                │  │
│  │ • ROS2TFPublisher.cs                      │  │
│  │ • Lidar2D.cs + ROS2LaserScanPublisher.cs  │  │
│  └───────────────────────────────────────────┘  │
│                                                  │
│  Environnement : Plane, Cubes (obstacles)       │
│  Physique : Rigidbody, Colliders                │
└─────────────────────────────────────────────────┘
```

## 🎨 Personnalisation

### Ajouter des Destinations

Dans `hospibot_web.py` :

```python
self.hospital_locations = {
    'ma_destination': {
        'x': 5.0,      # Position X Unity
        'y': -3.0,     # Position Y Unity  
        'theta': 0.0,  # Orientation
        'name': 'Ma Destination'
    }
}
```

### Modifier Vitesses

Dans l'interface web (Mode Admin) :
- Vitesse linéaire : 0.1 - 2.0 m/s
- Vitesse angulaire : 0.1 - 3.0 rad/s

### Changer Couleurs Interface

Dans `hospibot_web.py`, section CSS :

```css
:root {
    --primary: #3b82f6;      /* Bleu */
    --secondary: #8b5cf6;    /* Violet */
    --success: #10b981;      /* Vert */
    --danger: #ef4444;       /* Rouge */
}
```

## ✅ Checklist Complète

### Installation
- [ ] ROS2 Humble installé
- [ ] Python3 et pip installés
- [ ] Flask et Flask-CORS installés
- [ ] Package hospibot_interface créé
- [ ] Package compilé avec colcon

### Unity
- [ ] Projet Unity ouvert
- [ ] ROS2 For Unity installé
- [ ] Scripts ROS2 créés et attachés au Robot
- [ ] Hiérarchie organisée (Robot, LidarSensor, etc.)
- [ ] ROS Settings configuré (DDS, Domain 0)

### Test Initial
- [ ] Unity en Play → Aucune erreur console
- [ ] `./check_topics.sh` → Tous topics présents
- [ ] `./launch_hospibot.sh` → Interface démarre
- [ ] http://localhost:5000 accessible
- [ ] Mode User fonctionne (sélection destination)
- [ ] Mode Admin fonctionne (contrôle manuel)

### Test Complet
- [ ] Robot bouge avec contrôles manuels (Admin)
- [ ] Carte affiche position robot en temps réel
- [ ] LiDAR affiche obstacles (points rouges)
- [ ] Waypoints cliquables sur carte
- [ ] Destinations hospitalières fonctionnent
- [ ] Métriques mises à jour (position, vitesse)

## 📞 Support

**Logs Unity** :
- Console Unity : Rechercher erreurs rouges
- Player.log : `~/.config/unity3d/<Company>/<Project>/Player.log`

**Logs ROS2** :
```bash
ros2 topic list -v
ros2 topic hz /odom
ros2 topic bw /scan
```

**Logs Flask** :
- Directement dans le terminal où l'interface est lancée

## 🎉 Félicitations !

Vous avez maintenant un système complet :
- ✅ Simulation réaliste dans Unity
- ✅ Communication ROS2 bidirectionnelle
- ✅ Interface web moderne et intuitive
- ✅ Contrôle à distance via navigateur
- ✅ Visualisation temps réel

**Profitez de votre robot ! 🤖**
DOC_EOF

echo -e "${GREEN}✓${NC} Documentation créée : $ROS_WS/INTEGRATION_UNITY_HOSPIBOT.md"

# ================================================================
# FIN
# ================================================================

echo ""
echo "================================================================================"
echo -e "${GREEN}✅ INSTALLATION TERMINÉE !${NC}"
echo "================================================================================"
echo ""
echo -e "${BLUE}📁 Fichiers créés :${NC}"
echo "   • $ROS_WS/src/hospibot_interface/"
echo "   • $ROS_WS/launch_hospibot.sh"
echo "   • $ROS_WS/check_topics.sh"
echo "   • $ROS_WS/INTEGRATION_UNITY_HOSPIBOT.md"
echo ""
echo -e "${BLUE}📖 Documentation complète :${NC}"
echo "   cat $ROS_WS/INTEGRATION_UNITY_HOSPIBOT.md"
echo ""
echo -e "${BLUE}🚀 Prochaines étapes :${NC}"
echo ""
echo "1️⃣  Copier hospibot_web.py dans :"
echo "   $ROS_WS/src/hospibot_interface/hospibot_interface/hospibot_web.py"
echo ""
echo "2️⃣  Recompiler :"
echo "   cd $ROS_WS && colcon build --packages-select hospibot_interface"
echo ""
echo "3️⃣  Lancer Unity en mode Play ▶️"
echo ""
echo "4️⃣  Vérifier les topics :"
echo "   cd $ROS_WS && ./check_topics.sh"
echo ""
echo "5️⃣  Lancer l'interface :"
echo "   cd $ROS_WS && ./launch_hospibot.sh"
echo ""
echo "6️⃣  Ouvrir le navigateur :"
echo "   http://localhost:5000"
echo ""
echo "================================================================================"
echo ""

exit 0
