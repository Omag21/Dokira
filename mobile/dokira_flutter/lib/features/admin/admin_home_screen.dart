import 'package:flutter/material.dart';

import '../common/api_explorer_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ApiExplorerScreen(
      title: 'Dokira Mobile - Admin',
      sections: [
        ApiExplorerSection(
          title: 'Dashboard et Stats',
          actions: [
            ApiAction(title: 'Résumé dashboard', method: ApiMethod.get, path: '/admin/api/dashboard/summary'),
            ApiAction(title: 'Stats tableau bord', method: ApiMethod.get, path: '/admin/api/stats/dashboard'),
            ApiAction(title: 'Stats consultations', method: ApiMethod.get, path: '/admin/api/statistiques/consultations'),
            ApiAction(title: 'Stats revenus', method: ApiMethod.get, path: '/admin/api/statistiques/revenus'),
            ApiAction(title: 'Stats revenus médecins', method: ApiMethod.get, path: '/admin/api/statistiques/revenus-medecins'),
            ApiAction(title: 'Stats revenus catégories', method: ApiMethod.get, path: '/admin/api/statistiques/revenus-categories'),
          ],
        ),
        ApiExplorerSection(
          title: 'Inscriptions et Médecins',
          actions: [
            ApiAction(title: 'Inscriptions en attente', method: ApiMethod.get, path: '/admin/api/inscriptions-en-attente'),
            ApiAction(title: 'Statistiques inscriptions', method: ApiMethod.get, path: '/admin/api/inscriptions/statistiques'),
            ApiAction(title: 'Médecins en attente', method: ApiMethod.get, path: '/admin/api/medecins-en-attente'),
            ApiAction(title: 'Médecins actifs', method: ApiMethod.get, path: '/admin/api/medecins-actifs'),
            ApiAction(title: 'Tous les médecins', method: ApiMethod.get, path: '/admin/api/tous-medecins'),
            ApiAction(
              title: 'Approuver inscription',
              method: ApiMethod.postForm,
              path: '/admin/api/inscriptions/{profil_type}/{profil_id}/approuver',
              bodyFields: {'profil_type': 'medecin', 'profil_id': ''},
            ),
            ApiAction(
              title: 'Rejeter inscription',
              method: ApiMethod.postForm,
              path: '/admin/api/inscriptions/{profil_type}/{profil_id}/rejeter',
              bodyFields: {'profil_type': 'medecin', 'profil_id': '', 'motif': ''},
            ),
            ApiAction(
              title: 'Supprimer médecin',
              method: ApiMethod.delete,
              path: '/admin/api/medecins/{medecin_id}',
              queryFields: {'medecin_id': ''},
            ),
          ],
        ),
        ApiExplorerSection(
          title: 'Patients / Annonces / Partenaires',
          actions: [
            ApiAction(title: 'Patients', method: ApiMethod.get, path: '/admin/api/patients'),
            ApiAction(title: 'Annonces', method: ApiMethod.get, path: '/admin/api/annonces'),
            ApiAction(
              title: 'Ajouter annonce',
              method: ApiMethod.postForm,
              path: '/admin/api/annonces/ajouter',
              bodyFields: {'titre': '', 'contenu': '', 'date_expiration': ''},
            ),
            ApiAction(
              title: 'Supprimer annonce',
              method: ApiMethod.delete,
              path: '/admin/api/annonces/{annonce_id}',
              queryFields: {'annonce_id': ''},
            ),
            ApiAction(title: 'Partenaires', method: ApiMethod.get, path: '/admin/api/partenaires'),
            ApiAction(
              title: 'Ajouter partenaire',
              method: ApiMethod.postForm,
              path: '/admin/api/partenaires/ajouter',
              bodyFields: {'nom': '', 'description': '', 'lien': ''},
            ),
            ApiAction(
              title: 'Modifier partenaire',
              method: ApiMethod.putForm,
              path: '/admin/api/partenaires/{partenaire_id}',
              bodyFields: {'partenaire_id': '', 'nom': '', 'description': '', 'lien': ''},
            ),
            ApiAction(
              title: 'Supprimer partenaire',
              method: ApiMethod.delete,
              path: '/admin/api/partenaires/{partenaire_id}',
              queryFields: {'partenaire_id': ''},
            ),
          ],
        ),
        ApiExplorerSection(
          title: 'Messagerie / Notifications / IA',
          actions: [
            ApiAction(title: 'Contacts', method: ApiMethod.get, path: '/admin/api/contacts'),
            ApiAction(
              title: 'Messages conversation',
              method: ApiMethod.get,
              path: '/admin/api/messages/{contact_type}/{contact_id}',
              queryFields: {'contact_type': 'patient', 'contact_id': ''},
            ),
            ApiAction(
              title: 'Envoyer message',
              method: ApiMethod.postForm,
              path: '/admin/api/messages/send',
              bodyFields: {'destinataire_type': 'patient', 'destinataire_id': '', 'contenu': ''},
            ),
            ApiAction(title: 'Unread count', method: ApiMethod.get, path: '/admin/api/messages/unread-count'),
            ApiAction(title: 'Notifications summary', method: ApiMethod.get, path: '/admin/api/notifications/summary'),
            ApiAction(
              title: 'Broadcast notification',
              method: ApiMethod.postForm,
              path: '/admin/api/notifications/broadcast',
              bodyFields: {'titre': '', 'message': '', 'target': 'all'},
            ),
            ApiAction(title: 'Liste broadcasts', method: ApiMethod.get, path: '/admin/api/notifications/broadcast'),
            ApiAction(
              title: 'Chat IA admin',
              method: ApiMethod.postJson,
              path: '/admin/api/ia/chat',
              bodyFields: {'message': ''},
            ),
          ],
        ),
        ApiExplorerSection(
          title: 'Profil et Compte',
          actions: [
            ApiAction(title: 'Profil admin', method: ApiMethod.get, path: '/admin/api/profil'),
            ApiAction(
              title: 'Update profil admin',
              method: ApiMethod.postForm,
              path: '/admin/api/profil/update',
              bodyFields: {'nom': '', 'prenom': '', 'telephone': ''},
            ),
            ApiAction(title: 'Administrateurs', method: ApiMethod.get, path: '/admin/api/administrateurs'),
            ApiAction(
              title: 'Nommer admin (médecin)',
              method: ApiMethod.postForm,
              path: '/admin/api/administrateurs/nommer/{medecin_id}',
              bodyFields: {'medecin_id': ''},
            ),
            ApiAction(
              title: 'Retirer admin',
              method: ApiMethod.delete,
              path: '/admin/api/administrateurs/{admin_id}',
              queryFields: {'admin_id': ''},
            ),
            ApiAction(title: 'Déconnexion', method: ApiMethod.get, path: '/admin/deconnexion'),
            ApiAction(title: 'Supprimer compte admin', method: ApiMethod.delete, path: '/admin/api/delete-account'),
          ],
        ),
      ],
    );
  }
}

