const mongoose = require('mongoose');

const User = mongoose.model('User', {
    name: {
        type: String,
        required: true
    },
    lastname: {
        type: String,
        required: true
    },
    email: {
        type: String,
        required: true,
        unique: true 
    },
    password: {
        type: String,
        required: true,
        unique: true 
    },
    job: {
        type: String,
        required: true
    },
    age: {
        type: Number
    },
    likes: {
        type: Number
    },
    types: {
        type: String
    },
    competence: {
        type: [String]
    },
    image: {
        type: String,

    },
    bio:{
        type:String,
        default:"No bio available"
    },
    following: [
        {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User'
        }
    ],
    followers: [
        {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User'
        }
    ]
});

module.exports = User;
