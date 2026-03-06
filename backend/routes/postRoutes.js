const express = require("express");
const router = express.Router();
const multer = require("multer");
const path = require("path");
const fs = require("fs");
const mongoose = require("mongoose");
const Post = require("../models/Post");


// =============================
// Ensure uploads folder exists
// =============================
const uploadPath = path.join(__dirname, "../uploads");

if (!fs.existsSync(uploadPath)) {
  fs.mkdirSync(uploadPath, { recursive: true });
}


// =============================
// Multer Storage Config
// =============================
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, uploadPath);
  },
  filename: function (req, file, cb) {

    const cleanName = file.originalname
      .replace(/\s+/g, "_")
      .replace(/[^\w.-]/g, "");

    cb(null, Date.now() + "-" + cleanName);
  },
});

const upload = multer({ storage });


// =============================
// CREATE POST
// =============================
router.post("/create", upload.single("image"), async (req, res) => {
  try {

    const { userId, caption } = req.body;

    if (!req.file) {
      return res.status(400).json({ message: "Image is required" });
    }

    const newPost = new Post({
      userId: new mongoose.Types.ObjectId(userId),
      caption,
      image: "/uploads/" + req.file.filename,
      likes: [],
      comments: []
    });

    await newPost.save();

    res.status(201).json(newPost);

  } catch (error) {
    console.error("CREATE POST ERROR:", error);
    res.status(500).json({ message: "Failed to create post" });
  }
});


// =============================
// GET ALL POSTS (HOME FEED)
// =============================
router.get("/", async (req, res) => {
  try {

    const posts = await Post.find()
      .sort({ createdAt: -1 })
      .populate({
        path: "userId",
        select: "username profileImage"
      });

    const formattedPosts = posts.map(post => {
      const p = post.toObject();

      return {
        ...p,
        user: p.userId
      };
    });

    res.json(formattedPosts);

  } catch (error) {
    console.error("GET POSTS ERROR:", error);
    res.status(500).json({ message: "Failed to fetch posts" });
  }
});


// =============================
// GET POSTS BY USER (PROFILE)
// =============================
router.get("/user/:id", async (req, res) => {
  try {

    const posts = await Post.find({
      userId: new mongoose.Types.ObjectId(req.params.id)
    })
      .sort({ createdAt: -1 })
      .populate("userId", "username profileImage");

    // ===== ADDED BLOCK =====
    const formattedPosts = posts.map(post => {
      const p = post.toObject();
      p.user = p.userId;
      return p;
    });
    // =======================

    res.json(formattedPosts);

  } catch (error) {
    console.error("USER POSTS ERROR:", error);
    res.status(500).json({ message: "Failed to fetch user posts" });
  }
});


// =============================
// LIKE / UNLIKE POST
// =============================
router.put("/like/:id", async (req, res) => {
  try {

    const { userId } = req.body;

    const post = await Post.findById(req.params.id);

    if (!post) {
      return res.status(404).json({ message: "Post not found" });
    }

    const alreadyLiked = post.likes.some(
      (id) => id.toString() === userId
    );

    if (alreadyLiked) {

      post.likes = post.likes.filter(
        (id) => id.toString() !== userId
      );

    } else {

      post.likes.push(new mongoose.Types.ObjectId(userId));

    }

    await post.save();

    res.json(post);

  } catch (error) {
    console.error("LIKE ERROR:", error);
    res.status(500).json({ message: "Like failed" });
  }
});


// =============================
// COMMENT ON POST
// =============================
router.post("/comment/:id", async (req, res) => {
  try {

    const { userId, text } = req.body;

    if (!text || text.trim() === "") {
      return res.status(400).json({ message: "Comment cannot be empty" });
    }

    const post = await Post.findById(req.params.id);

    if (!post) {
      return res.status(404).json({ message: "Post not found" });
    }

    post.comments.push({
      userId: new mongoose.Types.ObjectId(userId),
      text,
      createdAt: new Date()
    });

    await post.save();

    res.json(post);

  } catch (error) {
    console.error("COMMENT ERROR:", error);
    res.status(500).json({ message: "Comment failed" });
  }
});


// =============================
// DELETE POST
// =============================
router.delete("/:id", async (req, res) => {
  try {

    const post = await Post.findById(req.params.id);

    if (!post) {
      return res.status(404).json({ message: "Post not found" });
    }

    const imagePath = path.join(__dirname, "..", post.image);

    if (fs.existsSync(imagePath)) {
      fs.unlinkSync(imagePath);
    }

    await Post.findByIdAndDelete(req.params.id);

    res.json({ message: "Post deleted successfully" });

  } catch (error) {
    console.error("DELETE POST ERROR:", error);
    res.status(500).json({ message: "Failed to delete post" });
  }
});


module.exports = router;