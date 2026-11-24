import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/donnees_test.dart';
import '../models/logement.dart';
import '../services/auth_service.dart';
import '../services/cloudinary_service.dart';
import '../services/logement_service.dart';
import '../theme.dart';

/// Une photo de l'annonce : soit déjà en ligne (url), soit choisie sur
/// l'appareil et pas encore envoyée (fichier + octets pour l'aperçu).
class _Photo {
  final String? url;
  final XFile? fichier;
  final Uint8List? octets;

  const _Photo.enLigne(String this.url)
      : fichier = null,
        octets = null;
  const _Photo.locale(XFile this.fichier, Uint8List this.octets) : url = null;
}

/// Met une majuscule au début : "kipe" -> "Kipe".
String _majuscule(String texte) {
  final t = texte.trim();
  return t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);
}

/// Écran PUBLIER UN LOGEMENT (côté hôte).
/// Avec [logement] : l'écran sert à MODIFIER cette annonce.
class PublierScreen extends StatefulWidget {
  final Logement? logement;

  const PublierScreen({super.key, this.logement});

  @override
  State<PublierScreen> createState() => _PublierScreenState();
}

class _PublierScreenState extends State<PublierScreen> {
  static const maxPhotos = 6;

  final _formKey = GlobalKey<FormState>();
  final _titre = TextEditingController();
  final _ville = TextEditingController();
  final _quartier = TextEditingController();
  final _description = TextEditingController();
  final _prix = TextEditingController();
  final _chambres = TextEditingController(text: '1');
  final _voyageurs = TextEditingController(text: '2');

  String _type = typesLogement.first;
  final Set<String> _equipements = {};

  final List<_Photo> _photos = [];

  bool _enCours = false;
  String _etape = '';
  String? _erreur;

  bool get _modification => widget.logement != null;

  @override
  void initState() {
    super.initState();
    final l = widget.logement;
    if (l != null) {
      // Mode MODIFICATION : on pré-remplit le formulaire.
      _titre.text = l.titre;
      _ville.text = l.ville;
      _quartier.text = l.quartier;
      _description.text = l.description;
      _prix.text = l.prixNuit.toStringAsFixed(0);
      _chambres.text = '${l.chambres}';
      _voyageurs.text = '${l.voyageursMax}';
      if (typesLogement.contains(l.type)) _type = l.type;
      _equipements.addAll(l.equipements);
      final urls = l.photos.isNotEmpty ? l.photos : [l.imageUrl];
      _photos.addAll(urls.where((u) => u.isNotEmpty).map(_Photo.enLigne));
    }
  }

  @override
  void dispose() {
    for (final c in [_titre, _ville, _quartier, _description, _prix, _chambres, _voyageurs]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _choisirPhotos() async {
    final choisies = await ImagePicker().pickMultiImage(
      maxWidth: 1600, // réduit les grosses photos => envoi plus rapide
      imageQuality: 80,
    );
    for (final photo in choisies) {
      if (_photos.length >= maxPhotos) break;
      _photos.add(_Photo.locale(photo, await photo.readAsBytes()));
    }
    if (mounted) setState(() {});
  }

  Future<void> _publier() async {
    setState(() => _erreur = null);
    if (!_formKey.currentState!.validate()) return;
    if (_photos.isEmpty) {
      setState(() => _erreur = 'Ajoute au moins une photo.');
      return;
    }

    setState(() => _enCours = true);
    try {
      // 1. Envoyer sur Cloudinary seulement les NOUVELLES photos.
      final aEnvoyer = _photos.where((p) => p.url == null).length;
      var envoyees = 0;
      final urls = <String>[];
      for (final photo in _photos) {
        if (photo.url != null) {
          urls.add(photo.url!); // déjà en ligne
        } else {
          envoyees++;
          setState(() => _etape = 'Envoi des photos ($envoyees/$aEnvoyer)…');
          urls.add(await CloudinaryService.envoyer(photo.fichier!));
        }
      }

      // 2. Enregistrer l'annonce dans Firestore.
      setState(() => _etape = 'Enregistrement de l\'annonce…');
      final logement = Logement(
        id: widget.logement?.id ?? '', // nouvelle annonce : Firestore crée l'identifiant
        titre: _majuscule(_titre.text),
        ville: _majuscule(_ville.text),
        quartier: _majuscule(_quartier.text),
        type: _type,
        description: _description.text.trim(),
        imageUrl: urls.first,
        photos: urls,
        prixNuit: double.parse(_prix.text.replaceAll(',', '.')),
        chambres: int.parse(_chambres.text),
        voyageursMax: int.parse(_voyageurs.text),
        note: widget.logement?.note ?? 0,
        equipements: _equipements.toList(),
        hoteId: AuthService.actuel!.uid,
      );
      if (_modification) {
        await LogementService.modifier(logement);
      } else {
        await LogementService.publier(logement);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_modification
              ? 'Annonce mise à jour ✅'
              : 'Ton logement est en ligne ! 🎉'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() => _erreur = 'L\'enregistrement a échoué : $e');
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const titreSection = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);

    return Scaffold(
      appBar: AppBar(
          title: Text(_modification ? 'Modifier l\'annonce' : 'Publier un logement')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ---------- Photos ----------
                Text('Photos (${_photos.length}/$maxPhotos)', style: titreSection),
                const SizedBox(height: 4),
                const Text('La première photo sera la photo principale.',
                    style: TextStyle(color: Couleurs.texteSecondaire, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _photos.length; i++) _apercu(i),
                    if (_photos.length < maxPhotos) _boutonAjouterPhoto(),
                  ],
                ),
                const SizedBox(height: 24),

                // ---------- Informations ----------
                const Text('Informations', style: titreSection),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titre,
                  decoration: const InputDecoration(
                      labelText: 'Titre de l\'annonce', hintText: 'Ex. Villa moderne avec piscine'),
                  validator: _obligatoire,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type de logement'),
                  items: [
                    for (final t in typesLogement) DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? _type),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ville,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Ville', hintText: 'Conakry'),
                        validator: _obligatoire,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _quartier,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Quartier', hintText: 'Ratoma'),
                        validator: _obligatoire,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Décris ton logement : quartier, vue, ambiance…',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => (v == null || v.trim().length < 20)
                      ? '20 caractères minimum'
                      : null,
                ),
                const SizedBox(height: 24),

                // ---------- Prix et capacité ----------
                const Text('Prix et capacité', style: titreSection),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _prix,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Prix par nuit', prefixText: '\$ '),
                  validator: (v) {
                    final prix = double.tryParse((v ?? '').replaceAll(',', '.'));
                    return (prix == null || prix <= 0) ? 'Prix invalide' : null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _champNombre(_chambres, 'Chambres')),
                    const SizedBox(width: 12),
                    Expanded(child: _champNombre(_voyageurs, 'Voyageurs max')),
                  ],
                ),
                const SizedBox(height: 24),

                // ---------- Équipements ----------
                const Text('Équipements', style: titreSection),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final e in tousEquipements)
                      FilterChip(
                        label: Text(e),
                        selected: _equipements.contains(e),
                        onSelected: (choisi) => setState(
                            () => choisi ? _equipements.add(e) : _equipements.remove(e)),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                if (_erreur != null) ...[
                  Text(_erreur!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                ],
                if (_enCours) ...[
                  Text(_etape, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                ],
                FilledButton.icon(
                  onPressed: _enCours ? null : _publier,
                  icon: _enCours
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(_modification ? 'Enregistrer les modifications' : 'Publier mon logement'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _obligatoire(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;

  Widget _champNombre(TextEditingController c, String libelle) => TextFormField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: libelle),
        validator: (v) {
          final n = int.tryParse(v ?? '');
          return (n == null || n < 1 || n > 50) ? 'Entre 1 et 50' : null;
        },
      );

  Widget _apercu(int i) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: _photos[i].url != null
              ? Image.network(_photos[i].url!, width: 100, height: 100, fit: BoxFit.cover)
              : Image.memory(_photos[i].octets!, width: 100, height: 100, fit: BoxFit.cover),
        ),
        if (i == 0)
          Positioned(
            left: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Couleurs.bleu,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('Principale',
                  style: TextStyle(color: Colors.white, fontSize: 10)),
            ),
          ),
        Positioned(
          right: 2,
          top: 2,
          child: InkWell(
            onTap: _enCours ? null : () => setState(() => _photos.removeAt(i)),
            child: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.black54,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _boutonAjouterPhoto() {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: _enCours ? null : _choisirPhotos,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: Couleurs.grisClair,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Couleurs.bleu),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, color: Couleurs.bleu),
            SizedBox(height: 4),
            Text('Ajouter', style: TextStyle(color: Couleurs.bleu, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
