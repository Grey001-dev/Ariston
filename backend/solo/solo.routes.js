import express from 'express'
import { getPractice,submitPractice,submitCbt } from './solo.controller.js'
import { verifyToken } from '../middleware/verifyToken.js';
export const soloRouter=express.Router();
soloRouter.post("/start",verifyToken,getPractice);
soloRouter.post("/custom/submit",verifyToken,submitPractice);
soloRouter.post("/cbt/submit",verifyToken,submitCbt);