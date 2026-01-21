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
