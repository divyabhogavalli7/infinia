const mongoose = require("mongoose");

const UserSchema = new mongoose.Schema(
{
  username: { 
    type: String, 
    required: true 
  },

  email: { 
    type: String 
  },

  password: { 
    type: String 
  },

  bio: { 
    type: String, 
    default: "" 
  },

  profileImage: { 
    type: String, 
    default: "" 
  },


  // ================= FOLLOW SYSTEM =================

  followers: [
    {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User"
    }
  ],

  following: [
    {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User"
    }
  ],

  followRequests: [
    {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User"
    }
  ],


  // ================= USER POSTS =================

  posts: [
    {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Post"
    }
  ]

},
{ timestamps: true }
);

module.exports = mongoose.model("User", UserSchema);