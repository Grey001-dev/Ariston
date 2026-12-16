// solo/solo.service.js
import Question from "../model/questionSchema.js"
import Session from "./session.schema.js";
import Answer from "../model/answerSchema.js";

const key = (q) => `${q.year}-${q.subject}-${q.question_number}`;
const fail = (status, message) => {
  const err = new Error(message);
  err.status = status;
  return err;
};

export const startCustom = async ({ userId, subjects, years, count, timing }) => {
    const yearList = [];
    for (let year = years.from; year <= years.to; year++) {
        yearList.push(String(year));
    }

  const questions = await Question.aggregate([
    { $match: { subject: { $in: subjects }, year: { $in: yearList } } },
    { $sample: { size: count } },
    { $project: { _id: 0, year: 1, subject: 1, question_number: 1, question_text: 1, options: 1, media_paths: 1 } },
  ]);

  const session = await Session.create({
    userId,
    mode: "custom",
    served: questions.map(({ year, subject, question_number }) => ({ year, subject, question_number })),
    endsAt: new Date(Date.now() + questions.length * timing * 1000),
  });

  return {
    sessionId: session._id,
    endsAt: session.endsAt,
    total: questions.length,
    questions,
  };
};

export const submitCustom=async({userId,sessionId,picks})=>{
    const session=await  Session.findOne({ _id: sessionId, userId, mode: "custom"})
    if (!session) throw fail(404, "Session not found");
    if (session.status === "ended") throw fail(400, "Already submitted")
    const pickMap = new Map(picks.map((p) => [key(p), p.choice]))
    const answers = await Answer.find({ $or: session.served.map((s) => ({
    year: s.year, subject: s.subject, question_number: s.question_number,
  })) }).lean();
    const answerMap = new Map(answers.map((a) => [key(a), a]));
    let score = 0
    const review = session.served.map((s) => {
    const real = answerMap.get(key(s))
    const choice = pickMap.get(key(s)) ?? null;
    const correct = choice !== null && choice === real?.correct_option;
    if (correct) score++
    return {
      year: s.year,
      subject: s.subject,
      question_number: s.question_number,
      choice,
      correct,
      correct_option: real?.correct_option,
      explanation: real?.explanation,
    }
  })
  session.answered = review
    .filter((r) => r.choice !== null)
    .map(({ year, subject, question_number, choice, correct }) => ({ year, subject, question_number, choice, correct }))
  session.score = score
  session.status = "ended"
  await session.save()

  return { score, total: session.served.length, review };
}

const CBT_DURATION_MS = 2 * 60 * 60 * 1000;
export const startCbt=async({userId,subjects,years})=>{
    const list = [...new Set((subjects ?? []).map((s) => s.toUpperCase()))];
    if (list.length !== 4) throw fail(400, "Pick exactly 4 subjects");
    if (!list.includes("ENGLISH")) throw fail(400, "Use of English is compulsory");

    const yearList = [];
    for (let y = years.from; y <= years.to; y++) {
        yearList.push(String(y))
    }

  const questions = await Question.find({ year: { $in: yearList }, subject: { $in: list } })
    .sort({ year: 1, subject: 1, question_number: 1 })
    .select("year subject question_number question_text options media_paths")
    .lean();

  if (!questions.length) throw fail(404, "No questions found");

  const session = await Session.create({
    userId,
    mode: "cbt",
    config: { subjects: list, years },
    served: questions.map(({ year, subject, question_number }) => ({ year, subject, question_number })),
    endsAt: new Date(Date.now() + CBT_DURATION_MS),
  })

  return { 
    sessionId: session._id, 
    endsAt: session.endsAt, 
    total: questions.length, 
    questions 
}
}