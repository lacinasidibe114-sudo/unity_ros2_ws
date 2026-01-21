# 🎮 GUIDE INTÉGRATION - INTERFACE WEB HOSPIBOT + UNITY

## 🎯 OBJECTIF

Intégrer l'interface web HospiBot (Flask + ROS2) avec votre projet Unity existant pour :
- ✅ Contrôler le robot depuis le navigateur
- ✅ Visualiser la carte et les données en temps réel
- ✅ Mode Utilisateur (navigation simple) + Mode Admin (contrôle complet)
- ✅ Compatible avec votre hiérarchie Unity actuelle

---

## 📁 STRUCTURE DU PROJET

Votre projet aura cette structure :

```
unity_ros2_project/
│
├── Unity_Project/                    # Votre projet Unity existant
│   ├── Assets/
│   │   └── Scripts/
│   │       ├── DifferentialDriveRobot.cs
│   │       ├── Lidar2D.cs
│   │       ├── ROS2LaserScanPublisher.cs
│   │       ├── ROS2OdometryPublisher.cs
│   │       ├── ROS2TFPublisher.cs
│   │       └── ROS2CmdVelSubscriber.cs
│   │
│   └── Hierarchy (votre scène Unity)
│       ├── Robot                     # Votre robot différentiel
│       ├── Plane                     # Sol
│       ├── Cubes (1-4)              # Obstacles/environnement
│       └── ROS2UnityManager         # Gestionnaire ROS2
│
└── ros2_workspace/                   # Workspace ROS2
    └── src/
        └── hospibot_interface/       # 🆕 NOUVEAU PACKAGE
            ├── hospibot_interface/
            │   ├── __init__.py
            │   └── hospibot_web.py   # Interface web (code fourni)
            │
            ├── package.xml
            ├── setup.py
            └── setup.cfg
```

---

## 🚀 ÉTAPE 1 : CRÉER LE PACKAGE ROS2

### 1.1 Créer le Package

```bash
# Aller dans votre workspace ROS2
cd ~/unity_ros2_ws/src

# Créer le package Python
ros2 pkg create --build-type ament_python hospibot_interface \
  --dependencies rclpy geometry_msgs nav_msgs sensor_msgs \
  nav2_msgs action_msgs std_msgs

cd hospibot_interface
```

### 1.2 Ajouter l'Interface Web

```bash
# Créer le fichier Python de l'interface
nano hospibot_interface/hospibot_web.py
```

**Copiez le code Python fourni** (le fichier complet que vous avez uploadé).

### 1.3 Installer Flask et dépendances

```bash
pip3 install flask flask-cors --break-system-packages
```

### 1.4 Modifier setup.py

```bash
nano setup.py
```

**Contenu** :
```python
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
    maintainer='votre_nom',
    maintainer_email='votre@email.com',
    description='Interface Web HospiBot pour Unity-ROS2',
    license='Apache License 2.0',
    tests_require=['pytest'],
    entry_points={
        'console_scripts': [
            'web_interface = hospibot_interface.hospibot_web:main',
        ],
    },
)
```

### 1.5 Compiler le Package

```bash
cd ~/unity_ros2_ws
colcon build --packages-select hospibot_interface
source install/setup.bash
```

---

## ⚙️ ÉTAPE 2 : ADAPTER LES SCRIPTS UNITY

### 2.1 Vérifier les Topics ROS2

**Dans `ROS2CmdVelSubscriber.cs`**, assurez-vous que le topic est :

```csharp
// Ligne à vérifier/modifier
private string topicName = "/diff_cont/cmd_vel_unstamped";
```

**Important** : L'interface web publie sur `/diff_cont/cmd_vel_unstamped`. Si votre script Unity utilise un autre topic (comme `/cmd_vel`), **modifiez-le pour correspondre**.

### 2.2 Vérifier ROS2LaserScanPublisher.cs

Le topic doit être `/scan` :

```csharp
private string topicName = "/scan";
```

### 2.3 Vérifier ROS2OdometryPublisher.cs

Le topic doit être `/odom` :

```csharp
private string topicName = "/odom";
```

### 2.4 Vérifier ROS2TFPublisher.cs

Doit publier les transforms `odom` → `base_link` → `laser_frame`.

---

## 🎮 ÉTAPE 3 : CONFIGURATION UNITY

### 3.1 Hiérarchie Unity Recommandée

Votre hiérarchie devrait ressembler à :

```
SampleScene
├── Main Camera
├── Directional Light
├── Global Volume
│
├── Robot                              # Votre robot principal
│   ├── Body (Rigidbody, Collider)
│   ├── LeftWheel
│   ├── RightWheel
│   ├── LidarSensor                   # GameObject avec Lidar2D.cs
│   │
│   └── Scripts (Components attachés au Robot)
│       ├── DifferentialDriveRobot.cs
│       ├── ROS2LaserScanPublisher.cs
│       ├── ROS2OdometryPublisher.cs
│       ├── ROS2TFPublisher.cs
│       └── ROS2CmdVelSubscriber.cs
│
├── Plane                             # Sol
├── Cube (1-4)                        # Obstacles/Murs
│
└── ROS2UnityManager                  # GameObject vide
    └── (pas de scripts requis ici si tout est sur Robot)
```

### 3.2 Configuration du Robot GameObject

**1. Composant Rigidbody** :
```
Mass: 50
Drag: 0.5
Angular Drag: 2.0
Use Gravity: ✓
Is Kinematic: ✗
```

**2. Composant Collider** :
- Box Collider ou Capsule Collider selon votre modèle

**3. Scripts attachés** :
- DifferentialDriveRobot.cs
- ROS2CmdVelSubscriber.cs
- ROS2OdometryPublisher.cs
- ROS2TFPublisher.cs

### 3.3 Configuration du LidarSensor

**GameObject** : `LidarSensor` (enfant de Robot)

**Position** : Au-dessus du robot (ex: Y = 0.5)

**Script attaché** : 
- Lidar2D.cs
- ROS2LaserScanPublisher.cs

**Paramètres Lidar2D** :
```
Num Rays: 360
Max Range: 10.0
Scan Frequency: 10
```

---

## 🔧 ÉTAPE 4 : MODIFICATION DE L'INTERFACE WEB

### 4.1 Adapter les Topics

Dans `hospibot_web.py`, **vérifiez ces lignes** (déjà correctes normalement) :

```python
# Ligne ~135
self.cmd_vel_pub = self.create_publisher(
    Twist, 
    '/diff_cont/cmd_vel_unstamped',  # ✓ Correspond à Unity
    10
)

# Ligne ~140
self.odom_sub = self.create_subscription(
    Odometry, 
    '/odom',  # ✓ Correspond à Unity
    self.odom_callback, 
    10
)

# Ligne ~141
self.scan_sub = self.create_subscription(
    LaserScan, 
    '/scan',  # ✓ Correspond à Unity
    self.scan_callback, 
    10
)
```

### 4.2 Adapter les Destinations Hospitalières

**Si vous voulez d'autres destinations**, modifiez la section (ligne ~160) :

```python
self.hospital_locations = {
    'reception': {'x': -12.0, 'y': 0.0, 'theta': 0.0, 'name': 'Réception'},
    # ... autres destinations
}
```

**Pour correspondre à votre environnement Unity** :
- Mesurez les positions dans Unity (Inspector)
- Ajoutez/modifiez les destinations

---

## 🚀 ÉTAPE 5 : LANCEMENT DU SYSTÈME

### 5.1 Terminal 1 : Lancer Unity

```bash
# Ouvrir votre projet Unity
# Appuyer sur Play ▶️
```

**Vérifier que** :
- ✅ Le robot est visible dans la scène
- ✅ Aucune erreur dans la Console Unity
- ✅ ROS2 For Unity est initialisé

### 5.2 Terminal 2 : Lancer l'Interface Web

```bash
# Source le workspace
cd ~/unity_ros2_ws
source install/setup.bash

# Lancer l'interface web
ros2 run hospibot_interface web_interface
```

**Vous devriez voir** :
```
================================================================================
🏥 HOSPIBOT - VERSION FINALE AVEC VISUELS NAV2
================================================================================
🔗 Interface Web:              http://192.168.1.XXX:5000
================================================================================

✅ TOUTES CORRECTIONS + VISUELS:
   🔥 Waypoints cliquables
   🔥 Métriques temps réel
   ...
================================================================================
```

### 5.3 Accéder à l'Interface

**Sur votre navigateur** :
```
http://192.168.1.XXX:5000
```

**Ou sur la même machine** :
```
http://localhost:5000
```

---

## 🎯 ÉTAPE 6 : TEST DE L'INTÉGRATION

### 6.1 Test Mode Utilisateur

1. **Ouvrir l'interface web**
2. **Sélectionner "Utilisateur"**
3. **Entrer votre nom**
4. **Sélectionner une destination** (ex: Réception)
5. **Cliquer "Appeler le robot"**

**Résultat attendu** :
- ✅ Le robot Unity se déplace vers la destination
- ✅ La barre de progression avance
- ✅ L'ETA se met à jour

### 6.2 Test Mode Admin

1. **Ouvrir l'interface web**
2. **Sélectionner "Administrateur"**
3. **Login** : `admin` / `admin123`

**Tests** :

#### A. Contrôle Manuel
- **Cliquer sur les flèches** ↑ ↓ ← →
- **Ou utiliser le clavier** : W A S D
- **Observer** : Le robot Unity se déplace

#### B. Carte Interactive
- **Voir le robot** (point vert) sur la carte
- **Cliquer sur la carte** pour ajouter des waypoints
- **Cliquer "➜"** sur un waypoint pour y aller

#### C. LiDAR
- **Observer** : Les points rouges représentant les obstacles détectés

#### D. Métriques
- **Position X/Y** : Met à jour la position du robot
- **Vitesse** : Affiche la vitesse actuelle
- **Orientation** : Affiche l'angle en degrés

---

## 🔍 VÉRIFICATION DES TOPICS ROS2

### Pendant que Unity et l'interface tournent :

```bash
# Terminal 3 : Lister les topics
ros2 topic list

# Devrait afficher :
# /scan
# /odom
# /tf
# /diff_cont/cmd_vel_unstamped
# /goal_pose
# /plan
# ... etc
```

### Vérifier les messages

```bash
# Voir les messages odométrie
ros2 topic echo /odom

# Voir les commandes de vitesse
ros2 topic echo /diff_cont/cmd_vel_unstamped

# Voir le LiDAR
ros2 topic echo /scan --no-arr
```

---

## 🐛 DÉPANNAGE

### Problème 1 : Le robot ne bouge pas

**Cause** : Topic cmd_vel incorrect

**Solution** :
1. Vérifier dans `ROS2CmdVelSubscriber.cs` :
   ```csharp
   private string topicName = "/diff_cont/cmd_vel_unstamped";
   ```

2. Vérifier dans `hospibot_web.py` :
   ```python
   self.cmd_vel_pub = self.create_publisher(Twist, '/diff_cont/cmd_vel_unstamped', 10)
   ```

3. Les deux doivent correspondre !

### Problème 2 : Pas de données LiDAR sur l'interface

**Cause** : Topic scan incorrect ou LiDAR non publié

**Solution** :
1. Vérifier que `ROS2LaserScanPublisher.cs` est attaché au robot
2. Vérifier le topic dans le script :
   ```csharp
   private string topicName = "/scan";
   ```
3. Tester manuellement :
   ```bash
   ros2 topic echo /scan --no-arr
   ```

### Problème 3 : Interface web ne se lance pas

**Cause** : Flask non installé ou port occupé

**Solution** :
```bash
# Installer Flask
pip3 install flask flask-cors --break-system-packages

# Vérifier le port 5000
sudo lsof -i :5000

# Si occupé, tuer le processus
kill -9 <PID>
```

### Problème 4 : Le robot dans Unity dévie

**Cause** : Conversion de repère Unity ↔ ROS2

**Solution** : Dans `ROS2OdometryPublisher.cs`, vérifier la conversion :
```csharp
// ROS2 utilise X forward, Y left, Z up
// Unity utilise X right, Y up, Z forward
msg.Pose.Pose.Position.X = transform.position.z;  // Unity Z → ROS2 X
msg.Pose.Pose.Position.Y = -transform.position.x; // Unity -X → ROS2 Y
msg.Pose.Pose.Position.Z = 0.0;
```

### Problème 5 : Erreur "ROS2 not initialized"

**Cause** : ROS2 For Unity non configuré

**Solution** :
1. Dans Unity : `Robotics` → `ROS Settings`
2. Vérifier :
   - ROS2 Protocol : `DDS`
   - Domain ID : `0`
3. Redémarrer Unity

---

## 📊 FLUX DE DONNÉES

```
┌─────────────────────────────────────────────────────────────────┐
│                         NAVIGATEUR WEB                          │
│                    http://localhost:5000                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │   Mode User  │  │  Mode Admin  │  │   Carte 2D   │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└────────────────┬────────────────────────────────────────────────┘
                 │
                 │ HTTP/WebSocket
                 │
┌────────────────▼────────────────────────────────────────────────┐
│               INTERFACE WEB (Flask + ROS2)                      │
│                  hospibot_web.py                                │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  • Reçoit commandes HTTP                                 │  │
│  │  • Publie /diff_cont/cmd_vel_unstamped                  │  │
│  │  • Subscribe /odom, /scan, /tf                          │  │
│  │  • Gère navigation Nav2 (optionnel)                     │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────┬────────────────────────────────────────────────┘
                 │
                 │ ROS2 Topics (DDS)
                 │
┌────────────────▼────────────────────────────────────────────────┐
│                    UNITY + ROS2 FOR UNITY                       │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  GameObject: Robot                                        │  │
│  │  ├─ DifferentialDriveRobot.cs (contrôle physique)       │  │
│  │  ├─ ROS2CmdVelSubscriber.cs                             │  │
│  │  │  └─ Subscribe: /diff_cont/cmd_vel_unstamped          │  │
│  │  │  └─ Applique vitesse au Rigidbody                    │  │
│  │  ├─ ROS2OdometryPublisher.cs                            │  │
│  │  │  └─ Publie: /odom (position du robot)                │  │
│  │  ├─ ROS2TFPublisher.cs                                  │  │
│  │  │  └─ Publie: /tf (transformations)                    │  │
│  │  └─ ROS2LaserScanPublisher.cs + Lidar2D.cs             │  │
│  │     └─ Publie: /scan (données LiDAR)                    │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                 │
│  Environnement Unity:                                           │
│  • Plane (sol)                                                  │
│  • Cubes (obstacles)                                            │
│  • Physique temps réel                                          │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🎨 PERSONNALISATION

### A. Ajouter des Destinations

Dans `hospibot_web.py` :

```python
self.hospital_locations = {
    'ma_destination': {
        'x': 5.0,      # Position X dans Unity
        'y': -3.0,     # Position Y dans Unity
        'theta': 0.0,  # Orientation (radians)
        'name': 'Ma Destination'
    },
    # ... autres destinations
}
```

### B. Modifier l'Apparence de l'Interface

Dans `hospibot_web.py`, section `HTML_TEMPLATE`, cherchez :

```css
:root {
    --primary: #3b82f6;      /* Couleur principale */
    --secondary: #8b5cf6;    /* Couleur secondaire */
    --success: #10b981;      /* Vert */
    --danger: #ef4444;       /* Rouge */
    /* ... modifiez selon vos goûts */
}
```

### C. Ajouter des Fonctionnalités

**Exemple** : Enregistrer un parcours

Dans `hospibot_web.py`, ajoutez :

```python
recorded_path = []

@app.route('/start_recording', methods=['POST'])
def start_recording():
    global recorded_path
    recorded_path = []
    return jsonify({'status': 'recording'})

@app.route('/stop_recording', methods=['POST'])
def stop_recording():
    global recorded_path
    # Sauvegarder recorded_path
    return jsonify({'status': 'saved', 'points': len(recorded_path)})
```

---

## 📦 FICHIERS FINAUX À AVOIR

### 1. Unity (Assets/Scripts/)
- ✅ DifferentialDriveRobot.cs
- ✅ Lidar2D.cs
- ✅ ROS2LaserScanPublisher.cs
- ✅ ROS2OdometryPublisher.cs
- ✅ ROS2TFPublisher.cs
- ✅ ROS2CmdVelSubscriber.cs

### 2. ROS2 (~/unity_ros2_ws/src/hospibot_interface/)
- ✅ hospibot_interface/hospibot_web.py
- ✅ package.xml
- ✅ setup.py
- ✅ setup.cfg

### 3. Hiérarchie Unity
- ✅ Robot (avec tous les scripts)
- ✅ LidarSensor (Lidar2D + Publisher)
- ✅ Plane (sol)
- ✅ Cubes (obstacles)

---

## ✅ CHECKLIST FINALE

Avant de lancer :

- [ ] Unity : Tous les scripts sont attachés au Robot
- [ ] Unity : ROS2 For Unity configuré (DDS, Domain 0)
- [ ] ROS2 : Package hospibot_interface compilé
- [ ] ROS2 : Flask installé (`pip3 install flask flask-cors`)
- [ ] Topics : Correspondance Unity ↔ Interface Web vérifiée
- [ ] Test : Unity en mode Play fonctionne sans erreur
- [ ] Test : Interface web se lance (`ros2 run hospibot_interface web_interface`)
- [ ] Test : Accès navigateur (http://localhost:5000)
- [ ] Test : Mode User - sélection destination fonctionne
- [ ] Test : Mode Admin - contrôle manuel fonctionne
- [ ] Test : Carte affiche le robot et les obstacles
- [ ] Test : LiDAR affiche les points rouges

---

## 🚀 COMMANDES DE LANCEMENT FINALES

**Terminal 1 - Unity** :
```bash
# Ouvrir Unity
# Charger votre scène
# Play ▶️
```

**Terminal 2 - Interface Web** :
```bash
cd ~/unity_ros2_ws
source install/setup.bash
ros2 run hospibot_interface web_interface
```

**Terminal 3 - Monitoring (optionnel)** :
```bash
# Voir tous les topics
ros2 topic list

# Monitorer un topic
ros2 topic echo /odom

# Voir le graphe ROS2
rqt_graph
```

**Navigateur** :
```
http://localhost:5000
```

---

## 🎉 RÉSULTAT FINAL

Vous aurez :
- ✅ Robot Unity contrôlable depuis navigateur web
- ✅ Visualisation temps réel (position, LiDAR, carte)
- ✅ Mode Utilisateur (sélection destination simple)
- ✅ Mode Admin (contrôle manuel + waypoints)
- ✅ Interface moderne et responsive
- ✅ Architecture modulaire et extensible

---

## 📚 DOCUMENTATION SUPPLÉMENTAIRE

**ROS2 For Unity** :
- https://github.com/RobotecAI/ros2-for-unity

**Flask** :
- https://flask.palletsprojects.com/

**ROS2 Navigation** :
- https://navigation.ros.org/

---

**Bon développement ! 🚀**

Si vous rencontrez des problèmes, consultez la section Dépannage ou ouvrez une issue !
