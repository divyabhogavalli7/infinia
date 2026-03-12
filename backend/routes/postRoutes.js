const express = require("express");
const router = express.Router();
const multer = require("multer");
const path = require("path");
const fs = require("fs");

const Post = require("../models/Post");
const Notification = require("../models/Notification");


// =============================
// Ensure uploads folder exists
// =============================
const uploadPath = path.join(__dirname, "../uploads");

if (!fs.existsSync(uploadPath)) {
  fs.mkdirSync(uploadPath, { recursive: true });
}


// =============================
// Multer Storage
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
  }
});

const upload = multer({ storage });


// =============================
// CREATE POST
// =============================
router.post("/create", upload.single("image"), async (req, res) => {
  try {

    const { userId, caption } = req.body;

    if (!userId) {
      return res.status(400).json("UserId required");
    }

    const newPost = new Post({
      userId,
      caption,
      image: "/uploads/" + req.file.filename,
      likes: [],
      comments: [],
      savedBy: []
    });

    await newPost.save();

    res.status(201).json(newPost);

  } catch (error) {
    console.log("CREATE POST ERROR:", error);
    res.status(500).json("Failed to create post");
  }
});


// =============================
// GET ALL POSTS
// =============================
router.get("/", async (req, res) => {
  try {

    const posts = await Post.find()
      .sort({ createdAt: -1 })
      .populate("userId", "username profileImage")
      .populate("comments.userId", "username profileImage");

    const formattedPosts = posts.map(post => {
      const p = post.toObject();
      return { ...p, user: p.userId };
    });

    res.json(formattedPosts);

  } catch (error) {
    console.log("GET POSTS ERROR:", error);
    res.status(500).json("Failed to fetch posts");
  }
});


// =============================
// GET POSTS BY USER
// =============================
router.get("/user/:id", async (req, res) => {
  try {

    const posts = await Post.find({ userId: req.params.id })
      .sort({ createdAt: -1 })
      .populate("userId", "username profileImage")
      .populate("comments.userId", "username profileImage");

    const formattedPosts = posts.map(post => {
      const p = post.toObject();
      p.user = p.userId;
      return p;
    });

    res.json(formattedPosts);

  } catch (error) {
    console.log("USER POSTS ERROR:", error);
    res.status(500).json("Failed to fetch user posts");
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
      return res.status(404).json("Post not found");
    }

    const alreadyLiked = post.likes.includes(userId);

    if (alreadyLiked) {

      post.likes = post.likes.filter(id => id.toString() !== userId);

    } else {

      post.likes.push(userId);

      // 🔔 create notification
      if (post.userId.toString() !== userId) {

        await Notification.create({
          userId: post.userId,
          fromUser: userId,
          type: "like",
          postId: post._id
        });

      }

    }

    await post.save();

    res.json(post);

  } catch (error) {
    console.log("LIKE ERROR:", error);
    res.status(500).json("Like action failed");
  }

});


// =============================
// COMMENT ON POST
// =============================
router.post("/comment/:id", async (req, res) => {

  try {

    const { userId, text } = req.body;

    if (!text || text.trim() === "") {
      return res.status(400).json("Comment cannot be empty");
    }

    const post = await Post.findById(req.params.id);

    if (!post) {
      return res.status(404).json("Post not found");
    }

    const comment = {
      userId,
      text,
      createdAt: new Date()
    };

    post.comments.push(comment);

    // 🔔 create notification
    if (post.userId.toString() !== userId) {

      await Notification.create({
        userId: post.userId,
        fromUser: userId,
        type: "comment",
        postId: post._id
      });

    }

    await post.save();

    res.json(post);

  } catch (error) {

    console.log("COMMENT ERROR:", error);
    res.status(500).json("Comment failed");

  }

});


// =============================
// DELETE POST
// =============================
router.delete("/:id", async (req, res) => {

  try {

    const post = await Post.findById(req.params.id);

    if (!post) {
      return res.status(404).json("Post not found");
    }

    const imagePath = path.join(__dirname, "..", post.image);

    if (fs.existsSync(imagePath)) {
      fs.unlinkSync(imagePath);
    }

    await Post.findByIdAndDelete(req.params.id);

    res.json("Post deleted successfully");

  } catch (error) {
    console.log("DELETE ERROR:", error);
    res.status(500).json("Delete failed");
  }

});


// =============================
// BOOKMARK POST
// =============================
router.post("/bookmark/:id", async (req, res) => {

  try {

    const { userId } = req.body;

    const post = await Post.findById(req.params.id);

    if (!post) {
      return res.status(404).json("Post not found");
    }

    const saved = post.savedBy.includes(userId);

    if (saved) {

      post.savedBy = post.savedBy.filter(id => id.toString() !== userId);

    } else {

      post.savedBy.push(userId);

    }

    await post.save();

    res.json(post);

  } catch (error) {
    console.log("BOOKMARK ERROR:", error);
    res.status(500).json("Bookmark failed");
  }

});


// =============================
// GET SAVED POSTS
// =============================
router.get("/saved/:userId", async (req, res) => {

  try {

    const posts = await Post.find({ savedBy: req.params.userId })
      .sort({ createdAt: -1 })
      .populate("userId", "username profileImage");

    const formattedPosts = posts.map(post => {
      const p = post.toObject();
      return { ...p, user: p.userId };
    });

    res.json(formattedPosts);

  } catch (error) {
    console.log("GET SAVED POSTS ERROR:", error);
    res.status(500).json("Failed to fetch saved posts");
  }

});


module.exports = router;