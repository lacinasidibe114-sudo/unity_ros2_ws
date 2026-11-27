<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=210&color=0:070A10,55:0B2A33,100:0FB5A0&text=HospiBot%20x%20Unity&fontColor=E8F3F1&fontSize=46&fontAlignY=36&desc=Simulation%20Unity%20%C2%B7%20ROS%202%20%C2%B7%20Interface%20web&descAlignY=57&descSize=17&animation=fadeIn" alt="HospiBot x Unity : Simulation Unity · ROS 2 · Interface web" width="100%" />

<p>
  <img src="https://img.shields.io/badge/ROS%202-Humble-22314E?style=flat-square&logo=ros&logoColor=white" alt="ROS 2 Humble" />
  <img src="https://img.shields.io/badge/Unity-simulation-000000?style=flat-square&logo=unity&logoColor=white" alt="Unity simulation" />
  <img src="https://img.shields.io/badge/Flask-API%20REST-000000?style=flat-square&logo=flask&logoColor=white" alt="Flask API REST" />
  <img src="https://img.shields.io/badge/Nav2-navigation-0B7285?style=flat-square" alt="Nav2 navigation" />
  <img src="https://img.shields.io/badge/Python-3.10%2B-3776AB?style=flat-square&logo=python&logoColor=white" alt="Python 3.10+" />
</p>

<p><b><a href="https://lacinasidibe114-sudo.github.io/lacina-portfolio/">Portfolio</a> · <a href="https://github.com/lacinasidibe114-sudo">Tous mes projets</a></b></p>

</div>

## 🎯 Vue d'Ensemble

Système complet d'interface web pour contrôler un robot hospitalier (HospiBot) simulé dans Unity via ROS2.

### Caractéristiques Principales

- 🤖 **Robot simulé** dans Unity avec physique réaliste
- 🌐 **Interface web** moderne avec 2 modes (Utilisateur + Administrateur)
- 📡 **Communication ROS2** bidirectionnelle (Unity ↔ Web)
- 🗺️ **Carte 2D** temps réel avec visualisation LiDAR
- 🎮 **Contrôle manuel** ou **navigation autonome**
- 📊 **Métriques** en temps réel (position, vitesse, orientation)

---

## 🚀 DÉMARRAGE RAPIDE (5 minutes)

### 1️⃣ Vérification des Prérequis

```bash
cd ~/unity_ros2_ws
./verif_prereqis.sh
```

### 2️⃣ Installation

```bash
source /opt/ros/humble/setup.bash
./install_hospibot_complete.sh
```

### 3️⃣ Configuration

Suivez le fichier **DEMARRAGE_RAPIDE.md** pour :
- Copier le code Python
- Compiler le package
- Configurer Unity

### 4️⃣ Lancement

```bash
# Terminal 1: Unity (Play ▶️)
# Terminal 2: Vérification
./check_topics.sh

# Terminal 3: Interface Web
./launch_hospibot.sh
```

**Navigateur** : http://localhost:5000

---

## 📁 Fichiers du Projet

### Scripts d'Installation

| Fichier | Description | Usage |
|---------|-------------|-------|
| `install_hospibot_complete.sh` | Installation automatique complète | `./install_hospibot_complete.sh` |
| `verif_prereqis.sh` | Vérification des prérequis | `./verif_prereqis.sh` |
| `launch_hospibot.sh` | Lance l'interface web | `./launch_hospibot.sh` |
| `check_topics.sh` | Vérifie les topics ROS2 | `./check_topics.sh` |

### Documentation

| Fichier | Description |
|---------|-------------|
| `README.md` | Ce fichier (vue d'ensemble) |
| `RESOLUTION_COMPLETE.md` | Guide complet de résolution du problème |
| `GUIDE_INSTALLATION_HOSPIBOT.md` | Guide d'installation détaillé |
| `DEMARRAGE_RAPIDE.md` | Démarrage rapide (5 minutes) |
| `GUIDE_INTEGRATION_WEB_UNITY.md` | Guide technique complet (60 pages) |

---

## 🛠️ Prérequis

### Système

- **OS** : Ubuntu 22.04 (ou compatible)
- **ROS2** : Humble
- **Python** : 3.10+
- **Unity** : 2021.3+ avec ROS2 For Unity

### Packages Python

- `flask`
- `flask-cors`
- `rclpy` (inclus avec ROS2)

### Outils ROS2

- `colcon`
- `ros2cli`

---

## 📊 Architecture du Système

```
┌─────────────────────┐
│   NAVIGATEUR WEB    │  http://localhost:5000
│  (User/Admin Mode)  │
└──────────┬──────────┘
           │
           │ HTTP
           │
┌──────────▼──────────┐
│  FLASK INTERFACE    │  hospibot_web.py
│   (Python + ROS2)   │
└──────────┬──────────┘
           │
           │ ROS2 Topics (DDS)
           │
┌──────────▼──────────┐
│   UNITY + ROS2      │  Simulation 3D
│   - Robot           │  - Physique
│   - LiDAR           │  - Environnement
│   - Scripts C#      │  - Collisions
└─────────────────────┘
```

---

## 📡 Topics ROS2

| Topic | Type | Direction | Description |
|-------|------|-----------|-------------|
| `/diff_cont/cmd_vel_unstamped` | `Twist` | Web → Unity | Commandes de vitesse |
| `/odom` | `Odometry` | Unity → Web | Position du robot |
| `/scan` | `LaserScan` | Unity → Web | Données LiDAR |
| `/tf` | `TFMessage` | Unity → Web | Transformations |

---

## 🎮 Fonctionnalités

### Mode Utilisateur 👤

- ✅ 8 destinations hospitalières prédéfinies
- ✅ Navigation automatique
- ✅ Suivi de progression temps réel
- ✅ ETA (temps d'arrivée estimé)
- ✅ Annulation de navigation

### Mode Administrateur 👨‍💼

- ✅ Contrôle manuel (W A S D / flèches / souris)
- ✅ Carte 2D avec layout hôpital
- ✅ Visualisation LiDAR (obstacles)
- ✅ Waypoints cliquables sur carte
- ✅ Métriques en temps réel
- ✅ Réglage des vitesses
- ✅ Modes SLAM / Nav2
- ✅ Zoom/Pan carte
- ✅ Destinations rapides

---

## 🔧 Installation Détaillée

### Étape 1 : Préparer l'Environnement

```bash
# Sourcer ROS2
source /opt/ros/humble/setup.bash

# Créer workspace (si nécessaire)
mkdir -p ~/unity_ros2_ws
cd ~/unity_ros2_ws
```

### Étape 2 : Vérifier les Prérequis

```bash
./verif_prereqis.sh
```

### Étape 3 : Installer

```bash
./install_hospibot_complete.sh
```

Le script va :
1. Vérifier ROS2 et Python3
2. Installer Flask et Flask-CORS
3. Créer le package `hospibot_interface`
4. Configurer setup.py, package.xml, setup.cfg
5. Créer les scripts de lancement
6. Générer la documentation

### Étape 4 : Copier le Code Python

```bash
# Le fichier hospibot_web.py doit être copié dans :
cp /chemin/vers/hospibot_web.py \
   ~/unity_ros2_ws/src/hospibot_interface/hospibot_interface/
```

### Étape 5 : Compiler

```bash
cd ~/unity_ros2_ws
colcon build --packages-select hospibot_interface
source install/setup.bash
```

---

## 🎯 Configuration Unity

### Hiérarchie de la Scène

```
SampleScene
├── Robot (GameObject principal)
│   ├── DifferentialDriveRobot.cs
│   ├── ROS2CmdVelSubscriber.cs
│   ├── ROS2OdometryPublisher.cs
│   └── ROS2TFPublisher.cs
│
├── LidarSensor (enfant de Robot)
│   ├── Lidar2D.cs
│   └── ROS2LaserScanPublisher.cs
│
├── Plane (sol)
└── Cubes (1-4) (obstacles)
```

### ROS2 For Unity Settings

Menu Unity : `Robotics` → `ROS Settings`
- **Protocol** : DDS
- **Domain ID** : 0
- **ROS2 Distro** : Humble

---

## 🧪 Tests de Validation

### Test 1 : Topics ROS2

```bash
cd ~/unity_ros2_ws
./check_topics.sh
```

**Résultat attendu** :
```
✓ /diff_cont/cmd_vel_unstamped
✓ /odom
✓ /scan
✓ /tf
```

### Test 2 : Unity

1. Lancer Unity
2. Play ▶️
3. Vérifier Console : Aucune erreur
4. Logs : "ROS2 initialized successfully"

### Test 3 : Interface Web

```bash
./launch_hospibot.sh
```

Ouvrir http://localhost:5000

**Mode Utilisateur** :
- Sélectionner destination → Robot bouge ✅

**Mode Administrateur** :
- Contrôle manuel → Robot bouge ✅
- Carte → Robot visible ✅
- LiDAR → Obstacles visibles ✅

---

## 🛠️ Dépannage

### Robot ne bouge pas

**Vérifiez** :
1. Unity en Play ▶️
2. Console Unity sans erreurs
3. Topic cmd_vel actif

```bash
ros2 topic echo /diff_cont/cmd_vel_unstamped
```

### Interface web ne démarre pas

```bash
# Réinstaller Flask
pip3 install flask flask-cors --break-system-packages

# Vérifier port
sudo lsof -i :5000

# Relancer
./launch_hospibot.sh
```

### Topics manquants

```bash
# Unity doit être en Play
# Vérifier scripts attachés au Robot
# Console Unity : chercher erreurs
```

---

## 📞 Commandes Utiles

```bash
# Lister topics
ros2 topic list

# Voir fréquence
ros2 topic hz /odom

# Voir info
ros2 topic info /diff_cont/cmd_vel_unstamped

# Graphe des nœuds
rqt_graph

# Compiler
cd ~/unity_ros2_ws
colcon build --packages-select hospibot_interface

# Sourcer
source install/setup.bash
```

---

## 📚 Documentation Complète

| Document | Contenu |
|----------|---------|
| **RESOLUTION_COMPLETE.md** | Résolution du problème + instructions |
| **GUIDE_INSTALLATION_HOSPIBOT.md** | Installation pas à pas |
| **DEMARRAGE_RAPIDE.md** | Guide rapide (5 min) |
| **GUIDE_INTEGRATION_WEB_UNITY.md** | Guide technique complet |

---

## 🎨 Personnalisation

### Modifier les Destinations

Éditez `hospibot_web.py` :

```python
self.hospital_locations = {
    'reception': {'x': -12.0, 'y': 0.0, 'theta': 0.0, 'name': 'Réception'},
    # Ajoutez vos destinations ici
}
```

### Modifier les Vitesses

```python
self.target_linear_speed = 0.5   # m/s
self.target_angular_speed = 1.0  # rad/s
```

---

## 🔐 Authentification Admin

**Login par défaut** :
- Username : `admin`
- Password : `admin123`

**Modifier** dans `hospibot_web.py` :

```python
ADMIN_CREDENTIALS = {
    'username': 'votre_username',
    'password': 'votre_password'
}
```

---

## 📊 Statistiques

- **Lignes de code Python** : ~2500+
- **Scripts C# Unity** : 7 fichiers (~1500 lignes)
- **Topics ROS2** : 4 principaux
- **Fréquence publication** : 10 Hz
- **Latence** : <20ms

---

## 🎉 Résultat Final

Après installation complète, vous aurez :

- ✅ Robot simulé avec physique réaliste
- ✅ Communication ROS2 bidirectionnelle
- ✅ Interface web moderne et intuitive
- ✅ 2 modes d'utilisation (User + Admin)
- ✅ Visualisation temps réel
- ✅ Navigation autonome
- ✅ Contrôle manuel
- ✅ Carte 2D interactive
- ✅ LiDAR fonctionnel

---

## 🚀 Pour Commencer

```bash
cd ~/unity_ros2_ws
./verif_prereqis.sh
```

Puis suivez **RESOLUTION_COMPLETE.md** ou **DEMARRAGE_RAPIDE.md**

---

## 📧 Support

Pour toute question :
1. Consultez la documentation
2. Vérifiez les logs
3. Consultez la console Unity
4. Utilisez `./check_topics.sh`

---

**Bon développement ! 🤖🏥**

*Projet HospiBot + Unity - Janvier 2026*

---

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&section=footer&height=110&color=0:0FB5A0,45:0B2A33,100:070A10" width="100%" alt="" />

<sub><b>Lacina Sidibé</b> · Élève-ingénieur Robotique &amp; IA · <a href="https://lacinasidibe114-sudo.github.io/lacina-portfolio/">Portfolio</a> · en recherche de PFE 2027</sub>

</div>
