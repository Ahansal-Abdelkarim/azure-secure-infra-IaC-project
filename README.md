# Architecture Cloud 3-Tiers Haute Disponibilité sur Microsoft Azure (IaC)

## 1. Présentation du Projet
Déploiement automatisé d'une infrastructure résiliente et isolée sur Microsoft Azure à l'aide de **Terraform**, conçue selon les piliers de fiabilité et de sécurité du **Microsoft Azure Well-Architected Framework**.

## 2. Architecture & Découpage Réseau
![Schéma d'architecture](./docs/architecture-diagram.png)

### Plan d'adressage (VNet : `10.0.0.0/16`)
* **`snet-appgw-public` (`10.0.1.0/24`)** : Exposition contrôlée via Azure Load Balancer Standard.
* **`snet-bastion` (`10.0.2.0/26`)** : Administration sécurisée sans exposition d'IP publiques sur les serveurs.
* **`snet-web-tier` (`10.0.10.0/24`)** : Couche applicative isolée, répartie sur plusieurs zones de disponibilité.
* **`snet-data-tier` (`10.0.20.0/24`)** : Couche base de données strictement cloisonnée.

## 3. Choix d'Architecture (Well-Architected)
* **Fiabilité** : Utilisation de Zones de Disponibilité (Availability Zones) et de sondes d'intégrité (Health Probes) sur le Load Balancer.
* **Sécurité** : Micro-segmentation réseau via des Network Security Groups (NSG) dédiés à chaque sous-réseau.
* **Excellence Opérationnelle** : Infrastructure 100 % codée (IaC), reproductible et versionnée sous Git.
