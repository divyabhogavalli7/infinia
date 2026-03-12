const mongoose = require("mongoose");

const PostSchema = new mongoose.Schema(
{
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "User", // IMPORTANT: this connects Post to User
    required: true
  },

  caption: {
    type: String,
    default: ""
  },

  image: {
    type: String,
    required: true
  },

  likes: [
    {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User"
    }
  ],
  

  comments: [
    {
      userId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: "User"
      },
      text: String,
      createdAt: {
        type: Date,
        default: Date.now
      }
    }
  ],
  savedBy: [{
  type: mongoose.Schema.Types.ObjectId,
  ref: "User"
}]

},

{ timestamps: true }
);

module.exports = mongoose.model("Post", PostSchema);