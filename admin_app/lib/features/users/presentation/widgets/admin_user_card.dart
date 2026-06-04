import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/response/user_list_response.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/community_card.dart';
import '../../../support/presentation/screens/chat_screen.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/models/request/user_list_request.dart';
import '../controllers/user_list_controller.dart';

class AdminUserCard extends ConsumerWidget {
  final UserData user;
  final VoidCallback onViewProfile;

  const AdminUserCard({
    super.key,
    required this.user,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CommunityCard(
      imageUrl: 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?w=200&q=80',
      name: user.name,
      subtitle: user.email,
      avatarBorderColor: user.isFraudulent
          ? AppTheme.danger
          : (user.status == 'active' ? AppTheme.success : AppTheme.textMutedLight),
      trailingAction: IconButton(
        icon: Icon(
          user.isFraudulent ? Icons.gavel_rounded : Icons.gavel_outlined,
          color: user.isFraudulent ? AppTheme.danger : AppTheme.textSecondaryDark,
        ),
        tooltip: user.isFraudulent ? 'Unmark Fraudulent' : 'Mark Fraudulent',
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: AppTheme.surfaceColorDark,
              title: Text(user.isFraudulent ? 'Remove Fraud Status' : 'Mark as Fraudulent', style: const TextStyle(color: Colors.white)),
              content: Text(
                user.isFraudulent 
                    ? 'Are you sure you want to remove the fraudulent blacklist from ${user.name}?' 
                    : 'Are you sure you want to blacklist ${user.name} as a fraudulent account?',
                style: const TextStyle(color: Colors.white70)
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(user.isFraudulent ? 'Unmark' : 'Blacklist', style: const TextStyle(color: AppTheme.danger)),
                ),
              ],
            ),
          );
          if (confirm != true) return;
          try {
            final dio = ref.read(dioProvider);
            await dio.put('admin/users/${user.userId}/fraud', data: {
              'isFraudulent': !user.isFraudulent
            });
            ref.invalidate(userListControllerProvider);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(user.isFraudulent ? 'Fraud status removed' : 'User blacklisted as Fraudulent'),
                  backgroundColor: AppTheme.success,
                ),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to update fraud status: $e'), backgroundColor: AppTheme.danger),
              );
            }
          }
        },
      ),
      onChat: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              receiverId: user.userId,
              receiverName: user.name,
              receiverImage: 'https://images.unsplash.com/photo-1633332755192-727a05c4013d?w=200&q=80',
            ),
          ),
        );
      },
      onView: onViewProfile,
      onDelete: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.surfaceColorDark,
            title: const Text('Delete User', style: TextStyle(color: Colors.white)),
            content: Text('Are you sure you want to delete ${user.name}?', style: const TextStyle(color: Colors.white70)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(

                onPressed: () async {
  Navigator.pop(context);

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Deleting user...'),
      duration: Duration(seconds: 1),
    ),
  );

  try {
    final dio = ref.read(dioProvider);

    final response = await dio.delete(
      'admin/users/${user.userId}',
    );

    if (response.statusCode == 200 ||
        response.statusCode == 204) {

      // REMOVE USER LOCALLY
      ref
          .read(userListControllerProvider.notifier)
          .removeUser(user.userId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User deleted successfully'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete user'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting user: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    }
  }
},
                // onPressed: () async {
                //   Navigator.pop(context); // Close dialog
                  
                //   ScaffoldMessenger.of(context).showSnackBar(
                //     const SnackBar(
                //       content: Text('Deleting user...'),
                //       duration: Duration(seconds: 1),
                //     ),
                //   );

                //   try {
                //     final dio = ref.read(dioProvider);
                //     final response = await dio.delete('admin/users/${user.userId}');
                    
                //     if (context.mounted) {
                //       ScaffoldMessenger.of(context).showSnackBar(
                //         const SnackBar(
                //           content: Text('User deleted successfully'),
                //           backgroundColor: AppTheme.success,
                //         ),
                //       );
                //       // Refresh list instantly locally
                //       ref.read(userListControllerProvider.notifier).removeUser(user.userId);
                //     }
                //   } catch (e) {
                //     if (context.mounted) {
                //       ScaffoldMessenger.of(context).showSnackBar(
                //         SnackBar(
                //           content: Text('Error deleting user: $e'),
                //           backgroundColor: AppTheme.danger,
                //         ),
                //       );
                //     }
                //   }
                // },
               
               
                child: const Text('Delete', style: TextStyle(color: AppTheme.danger)),
              ),
            ],
          ),
        );
      },
    );
  }
}
