import '../models/logement.dart';

/// Données de test en attendant le backend (étape 2).
/// Tu peux remplacer les URL par tes images Figma : mets-les dans
/// assets/images/ et écris par exemple 'assets/images/villa1.jpg'.
const logementsTest = <Logement>[
  Logement(
    id: 'l1',
    titre: 'Villa moderne',
    ville: 'Conakry',
    quartier: 'Ratoma',
    type: 'Maison',
    description:
        'Belle villa moderne avec piscine, située dans un quartier calme à '
        'Ratoma (Conakry), en bordure de plage.',
    imageUrl: 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=800',
    prixNuit: 150,
    chambres: 3,
    voyageursMax: 6,
    note: 4.8,
    equipements: ['Piscine', 'Climatisation', 'Wi-Fi', 'Parking'],
  ),
  Logement(
    id: 'l2',
    titre: 'Villa avec vue mer',
    ville: 'Conakry',
    quartier: 'Kipé',
    type: 'Maison',
    description: 'Grande villa lumineuse avec vue sur la mer, idéale pour les familles.',
    imageUrl: 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=800',
    prixNuit: 200,
    chambres: 4,
    voyageursMax: 8,
    note: 4.6,
    equipements: ['Piscine', 'Climatisation', 'Wi-Fi', 'Groupe électrogène'],
  ),
  Logement(
    id: 'l3',
    titre: 'Chambre deluxe',
    ville: 'Conakry',
    quartier: 'Kaloum',
    type: 'Chambre',
    description: 'Chambre confortable au centre-ville, proche des bureaux et du port.',
    imageUrl: 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=800',
    prixNuit: 100,
    chambres: 1,
    voyageursMax: 2,
    note: 4.3,
    equipements: ['Climatisation', 'Wi-Fi'],
  ),
  Logement(
    id: 'l4',
    titre: 'Appartement Dixinn',
    ville: 'Conakry',
    quartier: 'Dixinn',
    type: 'Appartement',
    description: 'Appartement meublé de 2 chambres, sécurisé, près de l\'université.',
    imageUrl: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800',
    prixNuit: 80,
    chambres: 2,
    voyageursMax: 4,
    note: 4.4,
    equipements: ['Climatisation', 'Wi-Fi', 'Groupe électrogène'],
  ),
  Logement(
    id: 'l5',
    titre: 'Maison au calme',
    ville: 'Kindia',
    quartier: 'Centre',
    type: 'Maison',
    description: 'Maison familiale entourée de verdure, à 2 h de Conakry.',
    imageUrl: 'https://images.unsplash.com/photo-1568605114967-8130f3a36994?w=800',
    prixNuit: 60,
    chambres: 3,
    voyageursMax: 6,
    note: 4.5,
    equipements: ['Parking', 'Wi-Fi'],
  ),
  Logement(
    id: 'l6',
    titre: 'Appartement Fouta',
    ville: 'Labé',
    quartier: 'Kouroula',
    type: 'Appartement',
    description: 'Appartement frais et calme au cœur du Fouta-Djalon.',
    imageUrl: 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800',
    prixNuit: 50,
    chambres: 2,
    voyageursMax: 4,
    note: 4.2,
    equipements: ['Wi-Fi', 'Groupe électrogène'],
  ),
];

const typesLogement = ['Maison', 'Appartement', 'Chambre'];

const tousEquipements = [
  'Piscine',
  'Climatisation',
  'Wi-Fi',
  'Parking',
  'Groupe électrogène',
];
