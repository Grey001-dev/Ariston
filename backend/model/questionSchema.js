import mongoose from "mongoose";

const questionSchema = new mongoose.Schema({
  year: { 
    type: String, 
    required: true 
},
  subject: {
     type: String, 
     uppercase: true, 
     trim: true,
     required: true 
    },
  question_number: { 
    type: Number, 
    required: true 
},
  question_text: { 
    type: String, 
    required: true 
},
  options: { 
    type: [String], 
    required: true 
},
  media_paths: { 
    type: [String], 
    default: [] 
},
  correctAnswer: { 
    type: String, 
    select: false 
},
select: { 
    type: Boolean, 
    default: false 
},
});

questionSchema.index({ year: 1, subject: 1, question_number: 1 }, { unique: true });
export default mongoose.model('Question', questionSchema);