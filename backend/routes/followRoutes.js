const express = require("express");
const router = express.Router();
const User = require("../models/User");

/// FOLLOW USER
router.put("/follow/:id", async (req,res)=>{

  const userToFollow = await User.findById(req.params.id);
  const currentUser = await User.findById(req.body.userId);

  if(!userToFollow.followers.includes(req.body.userId)){

    userToFollow.followers.push(req.body.userId);
    currentUser.following.push(req.params.id);

    await userToFollow.save();
    await currentUser.save();

    res.json({message:"User followed"});
  }
  else{
    res.json({message:"Already following"});
  }

});


/// UNFOLLOW USER
router.put("/unfollow/:id", async (req,res)=>{

  const userToUnfollow = await User.findById(req.params.id);
  const currentUser = await User.findById(req.body.userId);

  userToUnfollow.followers =
      userToUnfollow.followers.filter(
          id => id.toString() !== req.body.userId
      );

  currentUser.following =
      currentUser.following.filter(
          id => id.toString() !== req.params.id
      );

  await userToUnfollow.save();
  await currentUser.save();

  res.json({message:"User unfollowed"});

});


/// GET FOLLOWERS
router.get("/followers/:id", async (req,res)=>{

  const user = await User.findById(req.params.id)
      .populate("followers","username profileImage");

  res.json(user.followers);

});


/// GET FOLLOWING
router.get("/following/:id", async (req,res)=>{

  const user = await User.findById(req.params.id)
      .populate("following","username profileImage");

  res.json(user.following);

});

module.exports = router;