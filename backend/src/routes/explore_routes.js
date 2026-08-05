import { Router } from "express";
import {
  getExploreHeader,
  getBooksByGenre,
} from "../controllers/explore_controller.js";

const router = Router();

router.get("/header/:userId", getExploreHeader);
router.get("/books", getBooksByGenre);

export default router;
