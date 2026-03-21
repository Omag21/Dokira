import 'package:flutter/material.dart';

import '../common/api_explorer_screen.dart';

class MedecinHomeScreen extends StatelessWidget {
  const MedecinHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ApiExplorerScreen(
      title: 'Dokira Mobile - Médecin',
      sections: [
        ApiExplorerSection(
          title: 'Dashboard',
          actions: [
            ApiAction(title: 'Init dashboard', method: ApiMethod.get, path: '/medecin/api/dashboard/init'),
            ApiAction(title: 'Stats', method: ApiMethod.get, path: '/medecin/api/stats'),
            ApiAction(title: 'Historique', method: ApiMethod.get, path: '/medecin/api/historique'),
            ApiAction(title: 'Notifications summary', method: ApiMethod.get, path: '/medecin/api/notifications/summary'),
            ApiAction(title: 'Notifications list', method: ApiMethod.get, path: '/medecin/api/notifications/list'),
          ],
        ),
        ApiExplorerSection(
          title: 'Profil Médecin',
          actions: [
            ApiAction(title: 'Info profil', method: ApiMethod.get, path: '/medecin/api/info'),
            ApiAction(title: 'Profil complet', method: ApiMethod.get, path: '/medecin/api/profil/complete'),
            ApiAction(
              title: 'Mettre à jour profil',
              method: ApiMethod.postForm,
              path: '/medecin/api/profil/update',
              bodyFields: {
                'nom': '',
                'prenom': '',
                'telephone': '',
                'specialite': '',
                'ville': '',
                'adresse': ''
              },
            ),
            ApiAction(title: 'Supprimer compte', method: ApiMethod.delete, path: '/medecin/api/delete-account'),
          ],
        ),
        ApiExplorerSection(
          title: 'Patients / RDV / Consultations',
          actions: [
            ApiAction(title: 'Patients', method: ApiMethod.get, path: '/medecin/api/patients'),
            ApiAction(
              title: 'Détail patient',
              method: ApiMethod.get,
              path: '/medecin/api/patients/{patient_id}',
              queryFields: {'patient_id': ''},
            ),
            ApiAction(title: 'Rendez-vous', method: ApiMethod.get, path: '/medecin/api/rendez-vous'),
            ApiAction(
              title: 'Détail rendez-vous',
              method: ApiMethod.get,
              path: '/medecin/api/rendez-vous/{rdv_id}',
              queryFields: {'rdv_id': ''},
            ),
            ApiAction(
              title: 'Reporter rendez-vous',
              method: ApiMethod.postForm,
              path: '/medecin/api/rendez-vous/{rdv_id}/reporter',
              bodyFields: {'rdv_id': '', 'nouvelle_date': '', 'nouvelle_heure': '', 'raison': ''},
            ),
            ApiAction(title: 'Consultations', method: ApiMethod.get, path: '/medecin/api/consultations'),
            ApiAction(
              title: 'Détail consultation',
              method: ApiMethod.get,
              path: '/medecin/api/consultations/{consultation_id}',
              queryFields: {'consultation_id': ''},
            ),
            ApiAction(title: 'Dossiers médicaux', method: ApiMethod.get, path: '/medecin/api/dossiers-medicaux'),
          ],
        ),
        ApiExplorerSection(
          title: 'Messagerie',
          actions: [
            ApiAction(title: 'Conversations', method: ApiMethod.get, path: '/medecin/api/messagerie/conversations'),
            ApiAction(
              title: 'Conversation contact',
              method: ApiMethod.get,
              path: '/medecin/api/messagerie/conversation/{contact_id}',
              queryFields: {'contact_id': ''},
            ),
            ApiAction(
              title: 'Envoyer message patient',
              method: ApiMethod.postForm,
              path: '/medecin/api/messagerie/send',
              bodyFields: {'patient_id': '', 'contenu': ''},
            ),
            ApiAction(
              title: 'Répondre admin',
              method: ApiMethod.postForm,
              path: '/medecin/api/messagerie/reply-to-admin',
              bodyFields: {'message': ''},
            ),
            ApiAction(title: 'Patients pour messagerie', method: ApiMethod.get, path: '/medecin/api/messagerie/patients-list'),
          ],
        ),
        ApiExplorerSection(
          title: 'Analyses / Ordonnances',
          actions: [
            ApiAction(title: 'Patients analyses', method: ApiMethod.get, path: '/medecin/api/analyses/patients'),
            ApiAction(
              title: 'Analyses patient détail',
              method: ApiMethod.get,
              path: '/medecin/api/analyses/patient/{patient_id}',
              queryFields: {'patient_id': ''},
            ),
            ApiAction(
              title: 'Ajouter résultat analyse',
              method: ApiMethod.postForm,
              path: '/medecin/api/analyses/resultats',
              bodyFields: {'patient_id': '', 'titre': '', 'description': ''},
            ),
            ApiAction(
              title: 'Ajouter injection',
              method: ApiMethod.postForm,
              path: '/medecin/api/analyses/injections',
              bodyFields: {'patient_id': '', 'description': ''},
            ),
            ApiAction(title: 'Ordonnances', method: ApiMethod.get, path: '/medecin/api/ordonnances'),
            ApiAction(
              title: 'Créer ordonnance',
              method: ApiMethod.postForm,
              path: '/medecin/api/ordonnances/creer',
              bodyFields: {'patient_id': '', 'medicaments': '', 'instructions': ''},
            ),
            ApiAction(
              title: 'Télécharger ordonnance',
              method: ApiMethod.get,
              path: '/medecin/api/ordonnances/telecharger/{ordonnance_id}',
              queryFields: {'ordonnance_id': ''},
            ),
          ],
        ),
        ApiExplorerSection(
          title: 'Compte',
          actions: [
            ApiAction(title: 'Déconnexion', method: ApiMethod.get, path: '/medecin/deconnexionMedecin'),
          ],
        ),
      ],
    );
  }
}

