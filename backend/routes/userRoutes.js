const express = require("express");
const router = express.Router();
const { updateProfile } = require("../controllers/userController");
const User = require("../models/User");

const multer = require("multer");
const path = require("path");
const fs = require("fs");

/// ================= UPLOAD FOLDER =================
const uploadPath = path.join(__dirname, "../uploads");

if (!fs.existsSync(uploadPath)) {
  fs.mkdirSync(uploadPath, { recursive: true });
}

/// ================= MULTER STORAGE =================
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


/// ================= UPDATE PROFILE =================
router.put("/update", upload.single("profileImage"), updateProfile);


/// ================= GET USER PROFILE =================
router.get("/:id", async (req, res) => {

  try {

    const user = await User.findById(req.params.id);

    res.json(user);

  } catch (error) {

    console.log(error);

    res.status(500).json({
      message: "Error fetching user"
    });

  }

});


/// ================= FOLLOW USER =================
router.put("/follow/:id", async (req, res) => {

  try {

    const { userId } = req.body;

    const userToFollow = await User.findById(req.params.id);
    const currentUser = await User.findById(userId);

    if (!userToFollow || !currentUser) {
      return res.status(404).json({
        message: "User not found"
      });
    }

    if (!userToFollow.followers.includes(userId)) {

      userToFollow.followers.push(userId);
      currentUser.following.push(userToFollow._id);

      await userToFollow.save();
      await currentUser.save();
      await Notification.create({
        user: targetUserId,
        fromUser: currentUserId,
        type: "started following you"
      });

    }

    res.json({
      message: "User followed successfully"
    });

  } catch (error) {

    console.log(error);

    res.status(500).json({
      message: "Follow error"
    });

  }

});

/// ================= UNFOLLOW USER =================
router.put("/unfollow/:id", async (req, res) => {

  try {

    const { userId } = req.body;

    const userToUnfollow = await User.findById(req.params.id);
    const currentUser = await User.findById(userId);

    if (!userToUnfollow || !currentUser) {
      return res.status(404).json({
        message: "User not found"
      });
    }

    userToUnfollow.followers = userToUnfollow.followers.filter(
      id => id.toString() !== userId
    );

    currentUser.following = currentUser.following.filter(
      id => id.toString() !== userToUnfollow._id.toString()
    );

    await userToUnfollow.save();
    await currentUser.save();

    res.json({
      message: "Unfollowed successfully"
    });

  } catch (error) {

    console.log(error);

    res.status(500).json({
      message: "Unfollow error"
    });

  }

});

module.exports = router;