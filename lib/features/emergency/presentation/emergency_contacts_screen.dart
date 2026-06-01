import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridesquad/core/constants/app_colors.dart';
import 'package:ridesquad/features/auth/providers/auth_providers.dart';
import 'package:ridesquad/features/emergency/models/emergency_contact.dart';
import 'package:ridesquad/features/emergency/providers/emergency_providers.dart';

class EmergencyContactsScreen extends ConsumerWidget {
  const EmergencyContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('EMERGENCY CONTACTS')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showContactForm(context, ref),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: contactsAsync.when(
        data: (contacts) => contacts.isEmpty
            ? const Center(child: Text('No emergency contacts added yet.'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: contacts.length,
                itemBuilder: (context, index) {
                  final contact = contacts[index];
                  return Card(
                    color: AppColors.surface,
                    child: ListTile(
                      title: Text(contact.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(contact.relationship + ' • ' + contact.phoneNumber),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.phone, color: Colors.green, size: 20),
                            onPressed: () => ref.read(emergencySmsServiceProvider).makeCall(contact.phoneNumber),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () => _showContactForm(context, ref, contact),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                            onPressed: () => _deleteContact(context, ref, contact),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: ' + e.toString())),
      ),
    );
  }

  void _showContactForm(BuildContext context, WidgetRef ref, [EmergencyContact? contact]) {
    final nameController = TextEditingController(text: contact?.name);
    final phoneController = TextEditingController(text: contact?.phoneNumber);
    final relationController = TextEditingController(text: contact?.relationship);
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      builder: (context) => StatefulBuilder( // Use StatefulBuilder for local loading state
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                contact == null ? 'ADD CONTACT' : 'EDIT CONTACT',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(hintText: 'Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(hintText: 'Phone Number'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: relationController,
                decoration: const InputDecoration(hintText: 'Relationship'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isSaving 
                  ? null 
                  : () async {
                    if (nameController.text.isEmpty || phoneController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Name and Phone are required')),
                      );
                      return;
                    }

                    setModalState(() => isSaving = true);

                    try {
                      final uid = ref.read(authServiceProvider).currentUser?.uid;
                      if (uid == null) throw 'User not authenticated';

                      final newContact = EmergencyContact(
                        id: contact?.id ?? '',
                        name: nameController.text.trim(),
                        phoneNumber: phoneController.text.trim(),
                        relationship: relationController.text.trim(),
                      );

                      if (contact == null) {
                        await ref.read(emergencyRepositoryProvider).addContact(uid, newContact);
                      } else {
                        await ref.read(emergencyRepositoryProvider).updateContact(uid, newContact);
                      }
                      
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Contact saved!'), backgroundColor: Colors.green),
                        );
                      }
                    } catch (e) {
                      setModalState(() => isSaving = false);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to save: ' + e.toString()), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                child: Text(isSaving ? 'SAVING...' : (contact == null ? 'SAVE' : 'UPDATE')),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteContact(BuildContext context, WidgetRef ref, EmergencyContact contact) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact?'),
        content: const Text('Are you sure you want to remove this emergency contact?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('DELETE', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final uid = ref.read(authServiceProvider).currentUser?.uid;
        if (uid != null) {
          await ref.read(emergencyRepositoryProvider).deleteContact(uid, contact.id);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Delete failed: ' + e.toString()), backgroundColor: Colors.red),
          );
        }
      }
    }
  }
}
