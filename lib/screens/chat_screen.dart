import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import 'package:golpo/models/message_model.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/message_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';

class ChatScreen extends StatefulWidget {
  final String chatRoomId;
  final UserModel otherUser;

  const ChatScreen({
    super.key,
    required this.chatRoomId,
    required this.otherUser,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with WidgetsBindingObserver {
  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  // ============================================================
  // TYPING
  // ============================================================

  bool _isCurrentlyTyping = false;

  // ============================================================
  // MESSAGE / SCROLL STATE
  // ============================================================

  String? _lastMessageId;

  bool _firstMessageLoad = true;

  bool _scrollAfterSend = false;

  bool _scrollAfterGif = false;

  bool _scrolling = false;

  // ============================================================
  // KEYBOARD POSITION
  // ============================================================

  double _savedScrollOffset = 0.0;

  bool _keyboardWasVisible = false;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    final authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    final messageProvider = Provider.of<MessageProvider>(
      context,
      listen: false,
    );

    final currentUserId =
        authProvider.currentUser!.id;

    messageProvider.markMessagesAsSeen(
      widget.chatRoomId,
      currentUserId,
    );
  }

  // ============================================================
  // KEYBOARD CHANGE
  // ============================================================

  @override
  void didChangeMetrics() {
    if (!mounted) return;

    final views =
        WidgetsBinding.instance.platformDispatcher.views;

    if (views.isEmpty) return;

    final double bottomInset =
        views.first.viewInsets.bottom;

    final bool keyboardVisible =
        bottomInset > 0;

    // ----------------------------------------------------------
    // KEYBOARD OPENED
    // ----------------------------------------------------------

    if (keyboardVisible &&
        !_keyboardWasVisible) {
      if (scrollController.hasClients) {
        _savedScrollOffset =
            scrollController.offset;
      }
    }

    // ----------------------------------------------------------
    // KEYBOARD CLOSED
    // ----------------------------------------------------------

    if (!keyboardVisible &&
        _keyboardWasVisible) {
      // If user just sent a message/GIF,
      // DON'T restore the old position.
      //
      // The new-message handler will move
      // to the bottom.
      if (!_scrollAfterSend &&
          !_scrollAfterGif) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) {
          if (!mounted) return;

          if (!scrollController.hasClients) {
            return;
          }

          final double maxScroll =
              scrollController.position.maxScrollExtent;

          final double target =
              _savedScrollOffset.clamp(
            0.0,
            maxScroll,
          );

          scrollController.jumpTo(target);
        });
      }
    }

    _keyboardWasVisible =
        keyboardVisible;
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    WidgetsBinding.instance
        .removeObserver(this);

    final chatProvider =
        Provider.of<ChatProvider>(
      context,
      listen: false,
    );

    final authProvider =
        Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    chatProvider.setTypingStatus(
      widget.chatRoomId,
      authProvider.currentUser!.id,
      false,
    );

    messageController.dispose();
    scrollController.dispose();

    super.dispose();
  }

  // ============================================================
  // TYPING
  // ============================================================

  void onMessageChanged(String text) {
    final chatProvider =
        Provider.of<ChatProvider>(
      context,
      listen: false,
    );

    final authProvider =
        Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    final currentUserId =
        authProvider.currentUser!.id;

    final bool nowTyping =
        text.trim().isNotEmpty;

    if (nowTyping !=
        _isCurrentlyTyping) {
      _isCurrentlyTyping =
          nowTyping;

      chatProvider.setTypingStatus(
        widget.chatRoomId,
        currentUserId,
        nowTyping,
      );
    }
  }

  // ============================================================
  // CHECK NEAR BOTTOM
  // ============================================================

  bool _isNearBottom() {
    if (!scrollController.hasClients) {
      return true;
    }

    final position =
        scrollController.position;

    const double threshold = 120.0;

    return position.maxScrollExtent -
            position.pixels <=
        threshold;
  }

  // ============================================================
  // SCROLL TO BOTTOM
  // ============================================================

  Future<void> _scrollToBottom({
    bool animated = true,
  }) async {
    if (!mounted) return;

    if (_scrolling) return;

    _scrolling = true;

    try {
      await Future.delayed(
        const Duration(milliseconds: 50),
      );

      if (!mounted) return;

      if (!scrollController.hasClients) {
        return;
      }

      final double target =
          scrollController.position.maxScrollExtent;

      if (animated) {
        await scrollController.animateTo(
          target,
          duration:
              const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      } else {
        scrollController.jumpTo(target);
      }
    } finally {
      _scrolling = false;
    }
  }

  // ============================================================
  // SEND TEXT MESSAGE
  // ============================================================

  Future<void> sendMessage() async {
    final String text =
        messageController.text.trim();

    if (text.isEmpty) return;

    final authProvider =
        Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    final messageProvider =
        Provider.of<MessageProvider>(
      context,
      listen: false,
    );

    final chatProvider =
        Provider.of<ChatProvider>(
      context,
      listen: false,
    );

    final String currentUserId =
        authProvider.currentUser!.id;

    // Tell new-message handler to go bottom.
    _scrollAfterSend = true;

    // Clear input.
    messageController.clear();

    // Stop typing.
    _isCurrentlyTyping = false;

    await chatProvider.setTypingStatus(
      widget.chatRoomId,
      currentUserId,
      false,
    );

    await messageProvider.sendMessage(
      chatRoomId: widget.chatRoomId,
      senderId: currentUserId,
      receiverId: widget.otherUser.id,
      message: text,
      messageType: "text",
    );
  }

  // ============================================================
  // SEND GIF
  // ============================================================

  Future<void> sendGif(
    GifItem gif,
  ) async {
    final authProvider =
        Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    final messageProvider =
        Provider.of<MessageProvider>(
      context,
      listen: false,
    );

    final chatProvider =
        Provider.of<ChatProvider>(
      context,
      listen: false,
    );

    final String currentUserId =
        authProvider.currentUser!.id;

    // Tell new-message handler to go bottom.
    _scrollAfterGif = true;

    // Stop typing.
    _isCurrentlyTyping = false;

    await chatProvider.setTypingStatus(
      widget.chatRoomId,
      currentUserId,
      false,
    );

    await messageProvider.sendMessage(
      chatRoomId: widget.chatRoomId,
      senderId: currentUserId,
      receiverId: widget.otherUser.id,
      message: gif.url,
      messageType: "gif",
    );
  }

  // ============================================================
  // HANDLE MESSAGE CHANGES
  // ============================================================

  void _handleMessages(
    List<MessageModel> messages,
    String currentUserId,
  ) {
    if (messages.isEmpty) return;

    final MessageModel newestMessage =
        messages.last;

    final String newestId =
        newestMessage.id;

    // ==========================================================
    // FIRST LOAD
    // ==========================================================

    if (_firstMessageLoad) {
      _firstMessageLoad = false;

      _lastMessageId = newestId;

      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        _scrollToBottom(
          animated: false,
        );
      });

      return;
    }

    // ==========================================================
    // NO NEW MESSAGE
    // ==========================================================

    if (_lastMessageId == newestId) {
      return;
    }

    // ==========================================================
    // NEW MESSAGE
    // ==========================================================

    _lastMessageId = newestId;

    final bool isMyMessage =
        newestMessage.senderId ==
            currentUserId;

    // ==========================================================
    // MY MESSAGE
    // ==========================================================

    if (isMyMessage &&
        (_scrollAfterSend ||
            _scrollAfterGif)) {
      _scrollAfterSend = false;
      _scrollAfterGif = false;

      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        _scrollToBottom(
          animated: true,
        );
      });

      return;
    }

    // ==========================================================
    // OTHER USER'S MESSAGE
    // ==========================================================

    if (!isMyMessage &&
        _isNearBottom()) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        _scrollToBottom(
          animated: true,
        );
      });
    }
  }

  // ============================================================
  // OPEN GIF PICKER
  // ============================================================

  void openGifPicker() {
    // Close keyboard first if it is open.
    FocusScope.of(context).unfocus();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return GifPickerSheet(
          onGifSelected: (GifItem gif) {
            Navigator.pop(sheetContext);

            sendGif(gif);
          },
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final authProvider =
        Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    final messageProvider =
        Provider.of<MessageProvider>(
      context,
      listen: false,
    );

    final chatProvider =
        Provider.of<ChatProvider>(
      context,
      listen: false,
    );

    final String currentUserId =
        authProvider.currentUser!.id;

    return Scaffold(
      resizeToAvoidBottomInset: true,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor:
            const Color(0xFFFF5677),
        title: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .doc(widget.otherUser.id)
              .snapshots(),
          builder: (
            context,
            userSnapshot,
          ) {
            return StreamBuilder<String>(
              stream: chatProvider
                  .getTypingStatus(
                widget.chatRoomId,
              ),
              builder: (
                context,
                typingSnapshot,
              ) {
                final String typingUserId =
                    typingSnapshot.data ?? "";

                final bool otherUserTyping =
                    typingUserId ==
                        widget.otherUser.id;

                bool isOnline = false;

                if (userSnapshot.hasData &&
                    userSnapshot.data!.exists) {
                  final data =
                      userSnapshot.data!.data()
                          as Map<String, dynamic>;

                  isOnline =
                      data["isOnline"]
                              as bool? ??
                          false;
                }

                return Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    Text(
                      widget.otherUser.name,
                      style:
                          const TextStyle(
                        color: Colors.white,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    Text(
                      otherUserTyping
                          ? "typing..."
                          : isOnline
                              ? "Online"
                              : "Offline",
                      style:
                          const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: Column(
        children: [
          // ======================================================
          // MESSAGES
          // ======================================================

          Expanded(
            child:
                StreamBuilder<List<MessageModel>>(
              stream:
                  messageProvider.getMessages(
                widget.chatRoomId,
              ),
              builder: (
                context,
                snapshot,
              ) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                final List<MessageModel>
                    messages =
                    snapshot.data ?? [];

                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      "Say hello to ${widget.otherUser.name}!",
                    ),
                  );
                }

                // Handle scroll AFTER build.
                WidgetsBinding.instance
                    .addPostFrameCallback((_) {
                  if (!mounted) return;

                  _handleMessages(
                    messages,
                    currentUserId,
                  );

                  // Mark incoming messages as seen.
                  Provider.of<MessageProvider>(
                    context,
                    listen: false,
                  ).markMessagesAsSeen(
                    widget.chatRoomId,
                    currentUserId,
                  );
                });

                return ListView.builder(
                  key: const PageStorageKey(
                    "golpo_chat_messages",
                  ),
                  controller:
                      scrollController,
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  itemCount:
                      messages.length,
                  itemBuilder: (
                    context,
                    index,
                  ) {
                    final MessageModel message =
                        messages[index];

                    final bool isMe =
                        message.senderId ==
                            currentUserId;

                    final bool isGif =
                        message.messageType ==
                            "gif";

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin:
                            const EdgeInsets
                                .symmetric(
                          vertical: 4,
                        ),
                        constraints:
                            BoxConstraints(
                          maxWidth:
                              MediaQuery.of(
                                        context,
                                      )
                                      .size
                                      .width *
                                  0.72,
                        ),
                        child: isGif
                            ? _buildGifMessage(
                                message,
                                isMe,
                              )
                            : _buildTextMessage(
                                message,
                                isMe,
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // ======================================================
          // INPUT
          // ======================================================

          SafeArea(
            top: false,
            child: Padding(
              padding:
                  const EdgeInsets.fromLTRB(
                10,
                8,
                10,
                8,
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  // ------------------------------------------------
                  // GIF BUTTON
                  // ------------------------------------------------

                  Container(
                    width: 44,
                    height: 44,
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed:
                          openGifPicker,
                      icon: const Icon(
                        Icons.gif_box_outlined,
                        color:
                            Color(0xFFFF5677),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 7,
                  ),

                  // ------------------------------------------------
                  // TEXT FIELD
                  // ------------------------------------------------

                  Expanded(
                    child: TextField(
                      controller:
                          messageController,
                      onChanged:
                          onMessageChanged,
                      minLines: 1,
                      maxLines: 5,
                      decoration:
                          InputDecoration(
                        hintText:
                            "Type a message...",
                        filled: true,
                        fillColor:
                            Colors.grey.shade100,
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            24,
                          ),
                          borderSide:
                              BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 7,
                  ),

                  // ------------------------------------------------
                  // SEND BUTTON
                  // ------------------------------------------------

                  CircleAvatar(
                    radius: 22,
                    backgroundColor:
                        const Color(
                      0xFFFF5677,
                    ),
                    child: IconButton(
                      onPressed:
                          sendMessage,
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TEXT MESSAGE
  // ============================================================

  Widget _buildTextMessage(
    MessageModel message,
    bool isMe,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 10,
      ),
      decoration:
          BoxDecoration(
        gradient: isMe
            ? const LinearGradient(
                colors: [
                  Color(0xFFFF8C6B),
                  Color(0xFFFF5677),
                ],
              )
            : null,
        color: isMe
            ? null
            : Colors.grey.shade200,
        borderRadius:
            BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.end,
        children: [
          Text(
            message.message,
            style: TextStyle(
              color: isMe
                  ? Colors.white
                  : Colors.black87,
              fontSize: 15,
            ),
          ),

          if (isMe) ...[
            const SizedBox(
              height: 4,
            ),
            Icon(
              message.seen
                  ? Icons.done_all
                  : Icons.done,
              size: 14,
              color: message.seen
                  ? Colors.lightBlueAccent
                  : Colors.white70,
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // GIF MESSAGE
  // ============================================================

  Widget _buildGifMessage(
    MessageModel message,
    bool isMe,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.end,
      children: [
        ClipRRect(
          borderRadius:
              BorderRadius.circular(14),
          child: Image.network(
            message.message,
            width: 240,
            height: 180,
            fit: BoxFit.cover,
            gaplessPlayback: true,

            loadingBuilder: (
              context,
              child,
              loadingProgress,
            ) {
              if (loadingProgress == null) {
                return child;
              }

              return Container(
                width: 240,
                height: 180,
                color:
                    Colors.grey.shade200,
                child: const Center(
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
              );
            },

            errorBuilder: (
              context,
              error,
              stackTrace,
            ) {
              debugPrint(
                "GIF IMAGE ERROR: $error",
              );

              return Container(
                width: 240,
                height: 180,
                decoration:
                    BoxDecoration(
                  color:
                      Colors.grey.shade200,
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons
                        .broken_image_outlined,
                    size: 35,
                  ),
                ),
              );
            },
          ),
        ),

        if (isMe) ...[
          const SizedBox(
            height: 3,
          ),
          Icon(
            message.seen
                ? Icons.done_all
                : Icons.done,
            size: 14,
            color: message.seen
                ? Colors.lightBlueAccent
                : Colors.grey,
          ),
        ],
      ],
    );
  }
}

// ==================================================================
// GIF MODEL
// ==================================================================

class GifItem {
  final String id;
  final String title;
  final String url;
  final String previewUrl;

  const GifItem({
    required this.id,
    required this.title,
    required this.url,
    required this.previewUrl,
  });
}

// ==================================================================
// GIF PICKER
// ==================================================================

class GifPickerSheet
    extends StatefulWidget {
  final void Function(
    GifItem gif,
  ) onGifSelected;

  const GifPickerSheet({
    super.key,
    required this.onGifSelected,
  });

  @override
  State<GifPickerSheet> createState() =>
      _GifPickerSheetState();
}

class _GifPickerSheetState
    extends State<GifPickerSheet> {
  final TextEditingController
      searchController =
      TextEditingController();

  Timer? _searchTimer;

  List<GifItem> gifs = [];

  bool loading = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    loadTrending();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    searchController.dispose();

    super.dispose();
  }

  // ============================================================
  // API REQUEST
  // ============================================================

  Future<List<GifItem>> _requestGifs(
    String endpoint,
  ) async {
    try {
      final Uri uri =
          Uri.parse(endpoint);

      debugPrint(
        "GIF REQUEST: $uri",
      );

      final response = await http
          .get(
            uri,
            headers: {
              "Accept":
                  "application/json",
            },
          )
          .timeout(
            const Duration(
              seconds: 12,
            ),
          );

      debugPrint(
        "GIF STATUS: ${response.statusCode}",
      );

      if (response.statusCode != 200) {
        throw Exception(
          "HTTP ${response.statusCode}",
        );
      }

      final dynamic decoded =
          jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception(
          "Invalid API response",
        );
      }

      final dynamic rawData =
          decoded["data"];

      if (rawData is! List) {
        throw Exception(
          "No GIF data returned",
        );
      }

      final List<GifItem> results =
          rawData
              .whereType<
                  Map<String, dynamic>>()
              .map<GifItem>((item) {
        final String url =
            item["url"]?.toString() ??
                "";

        final String previewUrl =
            item["preview_url"]
                    ?.toString() ??
                url;

        return GifItem(
          id: item["id"]?.toString() ??
              "",
          title:
              item["title"]?.toString() ??
                  "",
          url: url,
          previewUrl: previewUrl,
        );
      }).where((gif) {
        return gif.url.isNotEmpty;
      }).toList();

      return results;
    } catch (e) {
      debugPrint(
        "GIF API ERROR: $e",
      );

      rethrow;
    }
  }

  // ============================================================
  // TRENDING
  // ============================================================

  Future<void> loadTrending() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final List<GifItem> results =
          await _requestGifs(
        "https://gifsnap.com/api/v1/gifs/trending"
        "?page=1&limit=30",
      );

      if (!mounted) return;

      setState(() {
        gifs = results;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        gifs = [];
        loading = false;
        errorMessage =
            "Could not load GIFs.";
      });
    }
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void onSearchChanged(
    String value,
  ) {
    _searchTimer?.cancel();

    if (value.trim().isEmpty) {
      loadTrending();
      return;
    }

    _searchTimer = Timer(
      const Duration(
        milliseconds: 500,
      ),
      () {
        searchGifs(
          value.trim(),
        );
      },
    );
  }

  Future<void> searchGifs(
    String query,
  ) async {
    if (!mounted) return;

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final String encoded =
          Uri.encodeQueryComponent(
        query,
      );

      final List<GifItem> results =
          await _requestGifs(
        "https://gifsnap.com/api/v1/gifs/search"
        "?q=$encoded&page=1&limit=30",
      );

      if (!mounted) return;

      setState(() {
        gifs = results;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        gifs = [];
        loading = false;
        errorMessage =
            "GIF search failed.";
      });
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    final double height =
        MediaQuery.of(context)
                .size
                .height *
            0.72;

    return Container(
      height: height,
      decoration:
          const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      child: Column(
        children: [
          // ------------------------------------------------------
          // HANDLE
          // ------------------------------------------------------

          const SizedBox(
            height: 10,
          ),

          Container(
            width: 45,
            height: 5,
            decoration:
                BoxDecoration(
              color:
                  Colors.grey.shade400,
              borderRadius:
                  BorderRadius.circular(
                10,
              ),
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          // ------------------------------------------------------
          // TITLE
          // ------------------------------------------------------

          const Text(
            "GIFs",
            style: TextStyle(
              fontSize: 20,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          // ------------------------------------------------------
          // SEARCH
          // ------------------------------------------------------

          Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 15,
            ),
            child: TextField(
              controller:
                  searchController,
              onChanged:
                  onSearchChanged,
              decoration:
                  InputDecoration(
                hintText:
                    "Search GIFs...",
                prefixIcon:
                    const Icon(
                  Icons.search,
                ),
                suffixIcon:
                    searchController
                            .text
                            .isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController
                                  .clear();

                              loadTrending();

                              setState(() {});
                            },
                            icon:
                                const Icon(
                              Icons.clear,
                            ),
                          )
                        : null,
                filled: true,
                fillColor:
                    Colors.grey.shade100,
                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    25,
                  ),
                  borderSide:
                      BorderSide.none,
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          // ------------------------------------------------------
          // CONTENT
          // ------------------------------------------------------

          Expanded(
            child: loading
                ? const Center(
                    child:
                        CircularProgressIndicator(),
                  )
                : errorMessage != null
                    ? _buildError()
                    : gifs.isEmpty
                        ? const Center(
                            child: Text(
                              "No GIFs found",
                            ),
                          )
                        : GridView.builder(
                            padding:
                                const EdgeInsets
                                    .all(
                              10,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount:
                                  3,
                              crossAxisSpacing:
                                  6,
                              mainAxisSpacing:
                                  6,
                              childAspectRatio:
                                  1,
                            ),
                            itemCount:
                                gifs.length,
                            itemBuilder:
                                (
                              context,
                              index,
                            ) {
                              final GifItem gif =
                                  gifs[index];

                              return GestureDetector(
                                onTap: () {
                                  widget
                                      .onGifSelected(
                                    gif,
                                  );
                                },
                                child:
                                    ClipRRect(
                                  borderRadius:
                                      BorderRadius
                                          .circular(
                                    10,
                                  ),
                                  child:
                                      Image.network(
                                    gif.previewUrl,
                                    fit: BoxFit.cover,

                                    loadingBuilder:
                                        (
                                      context,
                                      child,
                                      progress,
                                    ) {
                                      if (progress ==
                                          null) {
                                        return child;
                                      }

                                      return Container(
                                        color: Colors
                                            .grey
                                            .shade200,
                                        child:
                                            const Center(
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth:
                                                2,
                                          ),
                                        ),
                                      );
                                    },

                                    errorBuilder:
                                        (
                                      context,
                                      error,
                                      stackTrace,
                                    ) {
                                      return Container(
                                        color: Colors
                                            .grey
                                            .shade200,
                                        child:
                                            const Center(
                                          child:
                                              Icon(
                                            Icons
                                                .broken_image_outlined,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR UI
  // ============================================================

  Widget _buildError() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(25),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Icon(
              Icons
                  .wifi_off_rounded,
              size: 42,
              color:
                  Colors.grey.shade500,
            ),

            const SizedBox(
              height: 12,
            ),

            Text(
              errorMessage ??
                  "Something went wrong.",
              textAlign:
                  TextAlign.center,
              style:
                  TextStyle(
                color:
                    Colors.grey.shade700,
                fontSize: 15,
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            OutlinedButton(
              onPressed:
                  loadTrending,
              child:
                  const Text(
                "Try Again",
              ),
            ),
          ],
        ),
      ),
    );
  }
}