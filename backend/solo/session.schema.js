
import mongoose from "mongoose";

const keySchema = {
  year: { type: String, required: true },
  subject: { type: String, required: true },
  question_number: { type: Number, required: true },
};

const sessionSchema = new mongoose.Schema(
  {
    userId: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true, index: true },
    mode: { type: String, enum: ["cbt", "custom", "bitter_end"], required: true },
    status: { type: String, enum: ["active", "ended"], default: "active" },

    served: [{ _id: false, ...keySchema }],
    answered: [{ _id: false, ...keySchema, choice: String, correct: Boolean }],

    endsAt: Date,
    streak: { type: Number, default: 0 },//bitter end score
    score: Number,//cbt or custom score
  },
  { timestamps: true }
);

export default mongoose.model("Session", sessionSchema);