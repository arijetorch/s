const express = require("express");
const router = express.Router();
const Post = require("../models/post");
const authMiddleware = require("../middleware/auth");
const multer = require("multer");
const path = require("path");
const mongoose = require('mongoose');

const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, "uploads/posts/");
  },
  filename: function (req, file, cb) {
    cb(null, Date.now() + path.extname(file.originalname)); 
  },
});
const upload = multer({ storage: storage });

// === Create a new post ===
router.post("/posting", authMiddleware, upload.array("media", 5), async (req, res) => {
  try {
    const mediaUrls = req.files.map(file => `http://10.0.2.2:3000/uploads/posts/${file.filename}`);
    const newPost = new Post({
      userId: req.user._id,
      name: req.user.name,
      lastname: req.user.lastname,
      userAvatar: req.user.picture,
      mediaUrl: mediaUrls,  
      isVideo: req.files.some(file => file.mimetype.startsWith("video")),
      caption: req.body.caption,
    });
    await newPost.save();
    res.status(201);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// === Get a post by ID ===
router.get("/:id", authMiddleware, async (req, res) => {
  try {
    const userId = req.params.id;
    console.log("Fetching post by userId:", userId);

    // Optional: check if userId is a valid ObjectId if it's stored that way in your DB
    if (!mongoose.Types.ObjectId.isValid(userId)) {
      return res.status(400).json({ error: "Invalid user ID format" });
    }
    const post = await Post.findOne({ userId: userId });
    if (!post) {
      return res.status(404).json({ error: "Post not found for this user" });
    }
    console.log("Post found:", post);
    const formattedPost = {
      ...post.toObject(),
      likes: Array.isArray(post.likes) ? post.likes.length : 0,
      comments: Array.isArray(post.comments) ? post.comments.length : 0,
      isLiked: Array.isArray(post.likes) ? post.likes.includes(req.user.uid) : false,
    };
    res.status(200).json({ post: formattedPost });
  } catch (err) {
    console.error("Error fetching post:", err);
    res.status(500).json({ error: err.message });
  }
});

// === Like or unlike a post ===
router.post("/:id/like", authMiddleware, async (req, res) => {
  try {
    const postId = req.params.id;
    const userId = req.user.uid;

    const post = await Post.findById(postId);
    if (!post) return res.status(404).json({ error: "Post not found" });

    const alreadyLiked = post.likes.includes(userId);
    if (alreadyLiked) {
      post.likes = post.likes.filter(id => id !== userId);
    } else {
      post.likes.push(userId);
    }

    await post.save();
    res.status(200).json({
      liked: !alreadyLiked,
      likesCount: post.likes.length,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// === Add a comment ===
router.post("/:id/comment", authMiddleware, async (req, res) => {
  try {
    const postId = req.params.id;
    const { content } = req.body;

    if (!content) return res.status(400).json({ error: "Comment content is required" });

    const post = await Post.findById(postId);
    if (!post) return res.status(404).json({ error: "Post not found" });

    post.comments.push({
      userId: req.user.uid,
      username: `${req.user.name} ${req.user.lastname}`,
      content,
    });

    await post.save();
    res.status(201).json({
      message: "Comment added",
      commentsCount: post.comments.length,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});
//Deleting a post
router.delete("/:id", authMiddleware, async (req, res) => {
  try {
    const post = await Post.findById(req.params.id);
    if (!post) return res.status(404).json({ error: "Post not found" });

    if (post.userId !== req.user.uid)
      return res.status(403).json({ error: "Not authorized to delete this post" });

    await post.deleteOne();
    res.status(200).json({ message: "Post deleted successfully" });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});
//Editing Caption
router.put("/:id/caption", authMiddleware, async (req, res) => {
  try {
    const { caption } = req.body;
    const post = await Post.findById(req.params.id);

    if (!post) return res.status(404).json({ error: "Post not found" });

    if (post.userId !== req.user.uid)
      return res.status(403).json({ error: "Not authorized to edit this post" });

    post.caption = caption;
    await post.save();
    res.status(200).json({ message: "Caption updated", post });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});


module.exports = router;
