import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/chat/domain/entities/chat_entity.dart';
import 'package:furqan/features/chat/domain/repo/domain_chat_repo_abstract.dart';
import 'package:iconsax/iconsax.dart';
import '../cubit/chat_cubit.dart';
import 'chat_page.dart';

class ChatsListPage extends StatefulWidget {
  const ChatsListPage({super.key});

  @override
  State<ChatsListPage> createState() => _ChatsListPageState();
}

class _ChatsListPageState extends State<ChatsListPage> {
  late final DomainChatRepoAbstract repo;
  @override
  void initState() {
    repo = sl<DomainChatRepoAbstract>();
    super.initState();
  }

  Future<List<ChatEntity>> _loadChats() async {
    return await repo.getUserChats();
  }

  void _openChat(ChatEntity chat) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (context) => sl<ChatCubit>(),
          child: ChatPage(chatId: chat.id, chatTitle: chat.title ?? ""),
        ),
      ),
    );
    // Refresh the chat list when returning
    setState(() {});
  }

  void _startNewChat() async {
    // Create a new chat first
    final cubit = sl<ChatCubit>();
    await cubit.createChat();

    if (cubit.chatId != null && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BlocProvider.value(
            value: cubit,
            child: ChatPage(chatId: cubit.chatId!, chatTitle: 'New Chat'),
          ),
        ),
      );
      // Refresh the chat list when returning
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Row(
      //     children: [
      //       Text('chat_yourChats'.tr(), style: const TextStyle(fontSize: 16)),
      //     ],
      //   ),
      //   // actions: [
      //   //   IconButton(icon: const Icon(Icons.search), onPressed: () {}),
      //   //   IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
      //   // ],
      // ),
      body: FutureBuilder<List<ChatEntity>>(
        future: _loadChats(),
        builder: (context, snapshot) {
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error state
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'chat_failedToLoad'.tr(),
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => setState(() {}),
                    child: Text('chat_retry'.tr()),
                  ),
                ],
              ),
            );
          }

          final chats = snapshot.data ?? [];

          // Empty state
          if (chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.message, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'chat_noChatsTitle'.tr(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'chat_startNewChatHelp'.tr(),
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }

          // Chat list
          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final chat = chats[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).primaryColor.withOpacity(0.1),
                  child: Icon(
                    Iconsax.message,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                title: Text(
                  chat.title ?? 'chat_defaultTitle'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${'chat_created'.tr()} ${_formatDate(chat.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: () => _openChat(chat),
              );
            },
          );
        },
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 100),
        child: FloatingActionButton(
          onPressed: _startNewChat,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  String _formatDate(String createdAt) {
    try {
      final date = DateTime.parse(createdAt);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'date_today'.tr();
      } else if (difference.inDays == 1) {
        return 'date_yesterday'.tr();
      } else if (difference.inDays < 7) {
        return 'date_days_ago'.tr(
          namedArgs: {'count': difference.inDays.toString()},
        );
      } else {
        return DateFormat('MMM d').format(date);
      }
    } catch (e) {
      return '';
    }
  }
}
