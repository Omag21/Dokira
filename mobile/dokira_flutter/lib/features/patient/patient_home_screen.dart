import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_controller.dart';
import '../common/api_explorer_screen.dart';

class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiExplorerScreen(
      title: 'Dokira Mobile - Patient',
      sections: [
        const ApiExplorerSection(
          title: 'Dashboard',
          actions: [
            ApiAction(title: 'Stats dashboard', method: ApiMethod.get, path: '/api/dashboard/stats'),
            ApiAction(title: 'Initialisation complète', method: ApiMethod.get, path: '/api/dashboard/full-init'),
            ApiAction(title: 'Dashboard optimisé', method: ApiMethod.get, path: '/api/dashboard/optimized'),
            ApiAction(title: 'Notifications summary', method: ApiMethod.get, path: '/api/notifications/summary'),
            ApiAction(title: 'Notifications list', method: ApiMethod.get, path: '/api/notifications/list'),
          ],
        ),
        const ApiExplorerSection(
          title: 'Profil Patient',
          actions: [
            ApiAction(title: 'Info patient', method: ApiMethod.get, path: '/api/patient/info'),
            ApiAction(title: 'Info patient complète', method: ApiMethod.get, path: '/api/patient/full-info'),
            ApiAction(title: 'Info médicale', method: ApiMethod.get, path: '/api/patient/medical-info'),
            ApiAction(
              title: 'Mettre à jour infos profil',
              method: ApiMethod.postForm,
              path: '/api/patient/update',
              bodyFields: {'nom': '', 'prenom': '', 'telephone': '', 'adresse': ''},
            ),
            ApiAction(
              title: 'Mettre à jour infos médicales',
              method: ApiMethod.postForm,
              path: '/api/patient/update-medical',
              bodyFields: {
                'poids': '',
                'taille': '',
                'allergies': '',
                'antecedents': '',
                'groupe_sanguin': ''
              },
            ),
          ],
        ),
        const ApiExplorerSection(
          title: 'Rendez-vous et Médecins',
          actions: [
            ApiAction(title: 'Mes rendez-vous', method: ApiMethod.get, path: '/api/rendez-vous'),
            ApiAction(
              title: 'Créer rendez-vous',
              method: ApiMethod.postForm,
              path: '/api/rendez-vous/creer',
              bodyFields: {
                'medecin_id': '',
                'date_rdv': '',
                'heure_rdv': '',
                'type_consultation': '',
                'motif': ''
              },
            ),
            ApiAction(
              title: 'Modifier rendez-vous',
              method: ApiMethod.putForm,
              path: '/api/rendez-vous/{rdv_id}',
              bodyFields: {'rdv_id': '', 'date_rdv': '', 'heure_rdv': '', 'motif': ''},
            ),
            ApiAction(
              title: 'Supprimer rendez-vous',
              method: ApiMethod.delete,
              path: '/api/rendez-vous/{rdv_id}',
              queryFields: {'rdv_id': ''},
            ),
            ApiAction(title: 'Liste médecins', method: ApiMethod.get, path: '/api/medecins'),
            ApiAction(
              title: 'Détail médecin',
              method: ApiMethod.get,
              path: '/api/medecins/{medecin_id}',
              queryFields: {'medecin_id': ''},
            ),
          ],
        ),
        const ApiExplorerSection(
          title: 'Messagerie',
          actions: [
            ApiAction(title: 'Stats messagerie', method: ApiMethod.get, path: '/api/messagerie/stats'),
            ApiAction(title: 'Conversations', method: ApiMethod.get, path: '/api/messagerie/conversations'),
            ApiAction(
              title: 'Conversation médecin',
              method: ApiMethod.get,
              path: '/api/messagerie/conversation/{medecin_id}',
              queryFields: {'medecin_id': ''},
            ),
            ApiAction(
              title: 'Envoyer message à médecin',
              method: ApiMethod.postForm,
              path: '/api/messagerie/send',
              bodyFields: {'medecin_id': '', 'contenu': ''},
            ),
            ApiAction(
              title: 'Envoyer message admin',
              method: ApiMethod.postForm,
              path: '/api/messagerie/send-to-admin',
              bodyFields: {'admin_id': '', 'contenu': ''},
            ),
          ],
        ),
        const ApiExplorerSection(
          title: 'Documents / Ordonnances / Dossier',
          actions: [
            ApiAction(title: 'Mes documents', method: ApiMethod.get, path: '/api/documents'),
            ApiAction(
              title: 'Supprimer document',
              method: ApiMethod.delete,
              path: '/api/documents/{document_id}',
              queryFields: {'document_id': ''},
            ),
            ApiAction(title: 'Mes ordonnances', method: ApiMethod.get, path: '/api/ordonnances'),
            ApiAction(
              title: 'Télécharger ordonnance',
              method: ApiMethod.get,
              path: '/api/ordonnances/telecharger/{ordonnance_id}',
              queryFields: {'ordonnance_id': ''},
            ),
            ApiAction(title: 'Dossier médical', method: ApiMethod.get, path: '/api/dossier-medical'),
            ApiAction(title: 'Historique détaillé', method: ApiMethod.get, path: '/api/dossier-medical/historique-detaille'),
            ApiAction(title: 'Analyses patient', method: ApiMethod.get, path: '/api/patient/analyses'),
            ApiAction(title: 'Injections patient', method: ApiMethod.get, path: '/api/patient/injections'),
          ],
        ),
        const ApiExplorerSection(
          title: 'IA et compte',
          actions: [
            ApiAction(title: 'Chat IA - contexte', method: ApiMethod.get, path: '/api/chat-ia'),
            ApiAction(
              title: 'Chat IA - envoyer message',
              method: ApiMethod.postJson,
              path: '/api/chat-ia/message',
              bodyFields: {'message': ''},
            ),
            ApiAction(title: 'Vérifier auth', method: ApiMethod.get, path: '/api/check-auth'),
            ApiAction(title: 'Déconnexion', method: ApiMethod.get, path: '/deconnexion'),
            ApiAction(title: 'Supprimer compte patient', method: ApiMethod.delete, path: '/api/patient/delete-account'),
          ],
        ),
      ],
    );
  }
}

class PatientShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PatientShellAppBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        IconButton(
          onPressed: () => context.read<AuthController>().logout(),
          icon: const Icon(Icons.logout),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

