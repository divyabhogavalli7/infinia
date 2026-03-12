const mongoose = require("mongoose");

const UserSchema = new mongoose.Schema(
{
  username:{
    type:String,
    required:true
  },

  email:String,
  password:String,

  bio:{
    type:String,
    default:""
  },

  profileImage:{
    type:String,
    default:""
  },

  /// FOLLOW SYSTEM
  followers:[
    {
      type:mongoose.Schema.Types.ObjectId,
      ref:"User"
    }
  ],

  following:[
    {
      type:mongoose.Schema.Types.ObjectId,
      ref:"User"
    }
  ],

  posts:[
    {
      type:mongoose.Schema.Types.ObjectId,
      ref:"Post"
    }
  ]

},
{timestamps:true}
);

module.exports = mongoose.model("User",UserSchema);