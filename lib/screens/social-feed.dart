import 'dart:io';
import 'package:app/Choice-Screen/colors.dart';
import 'package:app/screens/profile.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../models/account.dart';
import '../services/auth_services.dart';

class FeedContent extends StatefulWidget {
  final Account account;
  const FeedContent({super.key, required this.account});

  @override
  State<FeedContent> createState() => _FeedContentState();
}

class _FeedContentState extends State<FeedContent> {
  final TextEditingController _captionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _image;
  File? _video;
  VideoPlayerController? _videoPlayerController;
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _captionController.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (mounted) {
        setState(() {
          _image = File(pickedFile.path);
          _video = null;
          _videoPlayerController?.dispose();
          _videoPlayerController = null;
        });
      }
    }
  }

  Future<void> _pickVideo() async {
    final XFile? pickedFile =
        await _picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (mounted) {
        setState(() {
          _video = File(pickedFile.path);
          _image = null;
          _videoPlayerController = VideoPlayerController.file(_video!);
          _videoPlayerController?.initialize().then((_) {
            if (mounted) {
              setState(() {});
              _videoPlayerController!.play();
            }
          });
        });
      }
    }
  }

  void _removeImage() {
    if (mounted) {
      setState(() => _image = null);
    }
  }

  void _removeVideo() {
    if (mounted) {
      setState(() {
        _video = null;
        _videoPlayerController?.dispose();
        _videoPlayerController = null;
      });
    }
  }

  Future<void> _createPost() async {
    if (_captionController.text.isNotEmpty ||
        (_image != null || _video != null)) {
      List<XFile> mediaFiles = [];
      if (_image != null) mediaFiles.add(XFile(_image!.path));
      if (_video != null) mediaFiles.add(XFile(_video!.path));

      await _authService.createPost(
          _captionController.text, mediaFiles, widget.account.id);

      if (mounted) {
        setState(() {
          _image = null;
          _video = null;
          _captionController.clear();
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a caption and media')),
      );
    }
  }

  Widget _buildMainFeed() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: widget.account.imageUrl.isNotEmpty
                            ? NetworkImage(widget.account.imageUrl)
                            : null,
                        child: widget.account.imageUrl.isEmpty
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _captionController,
                          decoration: const InputDecoration(
                            hintText: 'Share something with your network...',
                            border: InputBorder.none,
                          ),
                          maxLines: null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_image != null)
                    Stack(
                      children: [
                        Image.file(_image!),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: _removeImage,
                            child: const CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (_video != null && _videoPlayerController != null)
                    Stack(
                      children: [
                        AspectRatio(
                          aspectRatio:
                              _videoPlayerController!.value.aspectRatio,
                          child: VideoPlayer(_videoPlayerController!),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: _removeVideo,
                            child: const CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.image),
                        label: const Text("Photo"),
                      ),
                      ElevatedButton.icon(
                        onPressed: _createPost,
                        icon: const Icon(Icons.send),
                        label: const Text("Post"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> screens = [
      const Center(child: Text("Messages")),
      _buildMainFeed(),
      UserProfileScreen(user: widget.account),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Professional Networking',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: kbackgroundColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: GNav(
        backgroundColor: kbackgroundColor,
        activeColor: Colors.white,
        tabBackgroundColor: const Color.fromRGBO(81, 41, 201, 0.745),
        selectedIndex: _selectedIndex,
        onTabChange: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        tabs: const [
          GButton(
            icon: Icons.message,
            text: "Messages",
          ),
          GButton(
            icon: Icons.home,
            text: "Home",
          ),
          GButton(
            icon: Icons.person,
            text: "Profile",
          ),
        ],
      ),
    );
  }
}
