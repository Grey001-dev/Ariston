import Question from "../model/questionSchema.js";
import Answers from "../model/answerSchema.js";
import { startCustom,submitCustom,startCbt } from "./solo.service.js";
export const getPractice=async(req,res)=>{
  try {
    const {subjects,years,timing,mode,count}=req.body;
    if(!subjects?.length){
        return res.status(400).json({ message: "Pick at least one subject" });
    }
    if (mode === "custom") {
      if (!years?.from || !years?.to) {
        return res.status(400).json({ message: "Please select the subject years" });
      }
      if (!count || !timing) {
        return res.status(400).json({ message: "Count and timing are required" });
      }
      return res.json(await startCustom({ userId:req.user.id,subjects, years, count, timing }));
    }
    if (mode === "cbt") {
      if(!years?.from || !years?.to){
        return res.status(400).json({ message: "Please select the subject year" });
      }
      return res.json(await startCbt({ userId:req.user.id, subjects,years }));
    }
  } catch (error) {
    console.log(error);
    return res.status(error?.status || 500).json({message:error.message});
  }
}

export const submitPractice = async (req, res) => {
  try {
    const { sessionId, picks } = req.body;
    if(!sessionId || !picks){
      return res.status(400).json({message:"Invalid credentials"});
    }
    const result=await submitCustom({ userId: req.user.id, sessionId, picks });
    console.log("submitPractice result:", result);

    return res.status(200).json(result);
  } catch (err) {
    console.log(err);
    return res.status(err.status || 500).json({ message: err.message });
  }
};

export const submitCbt=async(req,res)=>{
  try {
    const { sessionId, picks } = req.body;
    if(!sessionId || !picks){
      return res.status(400).json({message:"Invalid credentials"});
    }
    const result=await submitCustom({ userId: req.user.id, sessionId, picks });
    console.log("submitPractice result:", result);

    return res.status(200).json(result);
  } catch (err) {
    console.log(err);
    return res.status(err.status || 500).json({ message: err.message });
  }
}

