import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/core/widgets/custom_button.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/ride_session/data/models/session_model.dart';
import 'package:ridesquad/features/ride_session/data/services/session_firestore_service.dart';
import 'package:ridesquad/features/ride_session/data/repositories/session_repository.dart';
import 'package:ridesquad/features/ride_session/providers/session_providers.dart';
import 'package:ridesquad/features/live_map/controllers/live_map_controller.dart';
import 'dart:developer' as dev;

class SessionLobbyScreen extends ConsumerWidget {
  final String sessionId;
  const SessionLobbyScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(sessionStreamProvider(sessionId));
    final currentUser = ref.watch(authServiceProvider).currentUser;

    ref.listen<AsyncValue<SessionModel?>>(sessionStreamProvider(sessionId), (previous, next) {
      next.whenData((session) {
        if (session != null) {
          if (session.status == 'active') {
            context.push('/live-map/' + sessionId);
          } else if (session.status == 'ended') {
            context.go('/summary/' + sessionId);
          }
        }
      });
    });

    return sessionAsync.when(
      data: (session) {
        if (session == null) {
          return const Scaffold(body: Center(child: Text('Session not found.')));
        }

        final String userId = currentUser?.uid ?? '';
        final isCreator = session.createdBy == userId;
        final isActive = session.status == 'active';

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            final action = await _showExitDialog(context, isCreator, isActive);
            if (!context.mounted) return;

            if (action == 'resume') {
              context.push('/live-map/' + sessionId);
            } else if (action == 'leave') {
              await ref.read(sessionRepositoryProvider).leaveSession(sessionId, userId);
              if (context.mounted) context.go('/home');
            } else if (action == 'end' && isCreator) {
              await ref.read(liveMapControllerProvider(sessionId).notifier).endRide();
            } else if (action == 'exit') {
              SystemNavigator.pop();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('RideSquad Lobby'),
              centerTitle: true,
            ),
            body: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, session),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'RIDERS JOINED',
                        style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          session.memberProfiles.length.toString() + ' active',
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.separated(
                      itemCount: session.memberProfiles.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final member = session.memberProfiles[index];
                        final isMemberHost = member.uid == session.createdBy;
                        return _buildMemberTile(context, member, isMemberHost, userId == member.uid);
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (isActive) ...[
                    CustomButton(
                      label: 'RESUME RIDE',
                      onPressed: () => context.push('/live-map/' + sessionId),
                    ),
                    const SizedBox(height: 12),
                    if (isCreator)
                      CustomButton(
                        label: 'END RIDE',
                        backgroundColor: Colors.red.withValues(alpha: 0.8),
                        onPressed: () => ref.read(liveMapControllerProvider(sessionId).notifier).endRide(),
                      ),
                  ] else ...[
                    if (isCreator)
                      CustomButton(
                        label: 'START RIDE',
                        onPressed: () async {
                          try {
                            await ref.read(sessionFirestoreServiceProvider).updateSessionStatus(sessionId, 'active');
                          } catch (e) {
                            dev.log('Error starting ride: ' + e.toString());
                          }
                        },
                      )
                    else
                      Column(
                        children: [
                          const Center(
                            child: Text(
                              'Waiting for host to start...',
                              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.white54),
                            ),
                          ),
                          const SizedBox(height: 16),
                          CustomButton(
                            label: 'LEAVE RIDE',
                            backgroundColor: AppColors.surface,
                            onPressed: () async {
                              await ref.read(sessionRepositoryProvider).leaveSession(sessionId, userId);
                              if (context.mounted) context.go('/home');
                            },
                          ),
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Error: ' + err.toString()))),
    );
  }

  Future<String?> _showExitDialog(BuildContext context, bool isCreator, bool isActive) async {
    return await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isActive ? 'Ride In Progress' : 'Leave Lobby?'),
        content: Text(isActive 
          ? 'What would you like to do with the active ride?' 
          : 'Are you sure you want to leave this ride lobby?'),
        actions: [
          if (isActive)
            TextButton(onPressed: () => Navigator.pop(context, 'resume'), child: const Text('RESUME RIDE')),
          
          TextButton(
            onPressed: () => Navigator.pop(context, isActive ? 'exit' : 'leave'), 
            child: Text(isActive ? 'EXIT APP' : 'LEAVE'),
          ),

          if (isCreator && isActive)
            TextButton(
              onPressed: () => Navigator.pop(context, 'end'),
              child: const Text('END RIDE', style: TextStyle(color: Colors.red)),
            ),
          
          if (!isActive)
             TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SessionModel session) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            session.rideName.toUpperCase(),
            style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                  fontSize: 20,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            session.rideType,
            style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
          const Divider(height: 40, color: Colors.white10),
          const Text('JOIN CODE', style: TextStyle(fontSize: 10, letterSpacing: 4, color: Colors.white38)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                session.sessionCode,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 10,
                  fontSize: 32,
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.copy, size: 20, color: Colors.white38),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: session.sessionCode));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied!')));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMemberTile(BuildContext context, SessionMember member, bool isHost, bool isMe) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundImage: NetworkImage(member.photoUrl),
            radius: 22,
            backgroundColor: AppColors.background,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              isMe ? member.name + ' (You)' : member.name,
              style: TextStyle(
                fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                fontSize: 16,
              ),
            ),
          ),
          if (isHost)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                border: Border.all(color: AppColors.primary),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: AppColors.primary, size: 14),
                  SizedBox(width: 4),
                  Text('HOST', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
