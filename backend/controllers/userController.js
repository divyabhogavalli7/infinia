const User = require("../models/User");
const path = require("path");
const fs = require("fs");

exports.updateProfile = async (req, res) => {

  try {

    const { userId, name, username, bio, email } = req.body;

    if (!userId) {
      return res.status(400).json({
        message: "User ID is required"
      });
    }

    /// ================= BUILD UPDATE DATA =================
    const updateData = {};

    if (name !== undefined) updateData.name = name;
    if (username !== undefined) updateData.username = username;
    if (bio !== undefined) updateData.bio = bio;
    if (email !== undefined) updateData.email = email;

    /// ================= HANDLE IMAGE =================
    if (req.file) {

      const newImage = "/uploads/" + req.file.filename;

      console.log("NEW IMAGE:", newImage);

      updateData.profileImage = newImage;

      /// delete old image
      const user = await User.findById(userId);

      if (user && user.profileImage) {

        const oldImagePath = path.join(
          __dirname,
          "..",
          user.profileImage
        );

        if (fs.existsSync(oldImagePath)) {

          fs.unlinkSync(oldImagePath);

          console.log("OLD IMAGE DELETED:", oldImagePath);

        }

      }

    }

    /// ================= UPDATE USER =================
    const updatedUser = await User.findOneAndUpdate(
      { _id: userId },
      { $set: updateData },
      {
        returnDocument: "after",
        runValidators: true
      }
    );

    if (!updatedUser) {
      return res.status(404).json({
        message: "User not found"
      });
    }

    console.log("UPDATED USER:", updatedUser);

    res.json({
      message: "Profile updated successfully",
      user: updatedUser
    });

  } catch (error) {

    console.log("UPDATE PROFILE ERROR:", error);

    res.status(500).json({
      message: "Failed to update profile"
    });

  }
  

};