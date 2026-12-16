import mongoose from "mongoose";

const answerSchema = new mongoose.Schema({
  year: { 
    type: String, 
    required: true 
},
  subject: { 
    type: String, 
    required: true 
},
  question_number: { 
    type: Number, 
    required: true 
},
  correct_option: { 
    type: String, 
    required: true, 
    enum: ['A', 'B', 'C', 'D'] 
},
  explanation: { 
    type: String, 
    default: '' 
},
});

answerSchema.index({ year: 1, subject: 1, question_number: 1 }, { unique: true });
export default mongoose.model("Answer",answerSchema);