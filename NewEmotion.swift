//
//  NewEmotion.swift
//  Puur
//
//  Created by Admin on 14/02/25.
//

import Foundation

let jsonData = """
[
  {
    "id": 1,
    "emotion": "Stress",
    "question": ""
  },
  {
    "id": 2,
    "emotion": "Overwhelmed",
    "question": ""
  },
  {
    "id": 3,
    "emotion": "Anxiety",
    "question": ""
  },
  {
    "id": 4,
    "emotion": "SUPRISE",
    "question": "What happy thing have you experienced in the past week, and how did it feel in your body?"
  },
  {
    "id": 5,
    "emotion": "Worry",
    "question": ""
  },
  {
    "id": 6,
    "emotion": "Avoidance",
    "question": ""
  },
  {
    "id": 7,
    "emotion": "Excitement",
    "question": ""
  },
  {
    "id": 8,
    "emotion": "SUPRISE",
    "question":   "Was there anything that was fearful to you recently, and how did that feel in your body?"
  },
  {
    "id": 9,
    "emotion": "Dread",
    "question": ""
  },
  {
    "id": 10,
    "emotion": "Fear",
    "question": ""
  },
  {
    "id": 11,
    "emotion": "Fear Of People",
    "question": ""
  },
  {
    "id": 12,
    "emotion": "SUPRISE",
    "question":   "What exciting thing have you experienced recently, and how did it feel in your body?"
  },
  {
    "id": 13,
    "emotion": "Vulnerability",
    "question": ""
  },
  {
    "id": 14,
    "emotion": "Admiration",
    "question": ""
  },
  {
    "id": 15,
    "emotion": "Reverence",
    "question": ""
  },
  {
    "id": 16,
    "emotion": "SUPRISE",
    "question":   "When have you achieved success, and how did that feel in your body?"
  },
  {
    "id": 17,
    "emotion": "Envy",
    "question": ""
  },
  {
    "id": 18,
    "emotion": "Jealousy",
    "question": ""
  },
  {
    "id": 19,
    "emotion": "Resentment",
    "question": ""
  },
  {
    "id": 20,
    "emotion": "SUPRISE",
    "question":   "Was there anything that was shameful to you, and how did that feel in your body?"
  },
  {
    "id": 21,
    "emotion": "Inner-Pain",
    "question": ""
  },
  {
    "id": 22,
    "emotion": "Judging",
    "question": ""
  },
  {
    "id": 23,
    "emotion": "Distrust",
    "question": ""
  },
  {
    "id": 24,
    "emotion": "SUPRISE",
    "question":   "Was there anything that was hurtful for you, and how did that feel in your body?"
  },
  {
    "id": 25,
    "emotion": "Boredom",
    "question": ""
  },
  {
    "id": 26,
    "emotion": "Disappointment",
    "question": ""
  },
  {
    "id": 27,
    "emotion": "Regret",
    "question": ""
  },
  {
    "id": 28,
    "emotion": "SUPRISE",
    "question":   "When was the last time you felt sad, and how did that feel in your body?"
  },
  {
    "id": 29,
    "emotion": "Bitterness",
    "question": ""
  },
  {
    "id": 30,
    "emotion": "Discouragement",
    "question": ""
  },
  {
    "id": 31,
    "emotion": "Frustration",
    "question": ""
  },
  {
    "id": 32,
    "emotion": "SUPRISE",
    "question":   "When was the last time someone showed you kindness, and how did it feel in your body?"
  },
  {
    "id": 33,
    "emotion": "Awe",
    "question": ""
  },
  {
    "id": 34,
    "emotion": "Wonder",
    "question": ""
  },
  {
    "id": 35,
    "emotion": "Confusion",
    "question": ""
  },
  {
    "id": 36,
    "emotion": "SUPRISE",
    "question":   "When was the last time you were deeply hugged, and how did that feel in your body?"
  },
  {
    "id": 37,
    "emotion": "Curiosity",
    "question": ""
  },
  {
    "id": 38,
    "emotion": "Interest",
    "question": ""
  },
  {
    "id": 39,
    "emotion": "Surprise",
    "question": ""
  },
  {
    "id": 40,
    "emotion": "SUPRISE",
    "question":   "Was there anything you saw recently that was cute, and how did it feel in your body?"
  },
  {
    "id": 41,
    "emotion": "Anguish",
    "question": ""
  },
  {
    "id": 42,
    "emotion": "Hopelessness",
    "question": ""
  },
  {
    "id": 43,
    "emotion": "Despair",
    "question": ""
  },
  {
    "id": 44,
    "emotion": "SUPRISE",
    "question":   "When was the last time you felt pain, and how did that feel in your body?"
  },
  {
    "id": 45,
    "emotion": "Sadness",
    "question": ""
  },
  {
    "id": 46,
    "emotion": "Grief",
    "question": ""
  },
  {
    "id": 47,
    "emotion": "Compassion",
    "question": ""
  },
  {
    "id": 48,
    "emotion": "SUPRISE",
    "question":   "What has angered you recently, and how did it feel in your body?"
  },
  {
    "id": 49,
    "emotion": "Self-Compassion",
    "question": ""
  },
  {
    "id": 50,
    "emotion": "Self-Pity",
    "question": ""
  },
  {
    "id": 51,
    "emotion": "Pity",
    "question": ""
  },
  {
    "id": 52,
    "emotion": "SUPRISE",
    "question":   "What was one of the best gifts you ever received, and how did that feel in your body?"
  },
  {
    "id": 53,
    "emotion": "Empathy",
    "question": ""
  },
  {
    "id": 54,
    "emotion": "Sympathy",
    "question": ""
  },
  {
    "id": 55,
    "emotion": "Boundaries",
    "question": ""
  },
  {
    "id": 56,
    "emotion": "SUPRISE",
    "question":  "Was there anything you felt anxious about recently, and how did it feel in your body?"
  },
  {
    "id": 57,
    "emotion": "Safety",
    "question": ""
  },
  {
    "id": 58,
    "emotion": "Relaxed",
    "question": ""
  },
  {
    "id": 59,
    "emotion": "Freedom",
    "question": ""
  },
  {
    "id": 60,
    "emotion": "SUPRISE",
    "question":   "When was the last time you felt beautiful or strong, and how did that feel in your body?"
  },
  {
    "id": 61,
    "emotion": "Comparative Suffering",
    "question": ""
  },
  {
    "id": 62,
    "emotion": "Shame",
    "question": ""
  },
  {
    "id": 63,
    "emotion": "Perfectionism",
    "question": ""
  },
  {
    "id": 64,
    "emotion": "SUPRISE",
    "question":   "When did something amazing happen to you, and how did that feel in your body?"
  },
  {
    "id": 65,
    "emotion": "Guilt",
    "question": ""
  },
  {
    "id": 66,
    "emotion": "Humiliation",
    "question": ""
  },
  {
    "id": 67,
    "emotion": "Embarrassment",
    "question": ""
  },
  {
    "id": 68,
    "emotion": "SUPRISE",
    "question":   "When was the last time you were in nature, and how did it feel in your body?"
  },
  {
    "id": 69,
    "emotion": "Belonging",
    "question": ""
  },
  {
    "id": 70,
    "emotion": "Rejection",
    "question": ""
  },
  {
    "id": 71,
    "emotion": "Faking It",
    "question": ""
  },
  {
    "id": 72,
    "emotion": "SUPRISE",
    "question":   "When was the last time you heard birds chirping, and how did it feel in your body?"
  },
  {
    "id": 73,
    "emotion": "Connection",
    "question": ""
  },
  {
    "id": 74,
    "emotion": "Disconnection",
    "question": ""
  },
  {
    "id": 75,
    "emotion": "Insecurity",
    "question": ""
  },
  {
    "id": 76,
    "emotion": "SUPRISE",
    "question":   "When was the last time you felt the wind, and how did that feel in your body?"
  },
  {
    "id": 77,
    "emotion": "Invisibility",
    "question": ""
  },
  {
    "id": 78,
    "emotion": "Loneliness",
    "question": ""
  },
  {
    "id": 79,
    "emotion": "Happiness",
    "question": ""
  },
  {
    "id": 80,
    "emotion": "SUPRISE",
    "question":   "When did you see or play with your favorite animal, and how did it feel in your body?"
  },
  {
    "id": 81,
    "emotion": "Peace",
    "question": ""
  },
  {
    "id": 82,
    "emotion": "Stillness",
    "question": ""
  },
  {
    "id": 83,
    "emotion": "Contentment",
    "question": ""
  },
  {
    "id": 84,
    "emotion": "SUPRISE",
    "question":   "When did you visit your favorite place, and how did it feel in your body?"
  },
  {
    "id": 85,
    "emotion": "Foreboding Joy",
    "question": ""
  },
  {
    "id": 86,
    "emotion": "Relief",
    "question": ""
  },
  {
    "id": 87,
    "emotion": "Tranquility",
    "question": ""
  },
  {
    "id": 88,
    "emotion": "SUPRISE",
    "question":   "When did you show kindness to someone, and how did that feel in your body?"
  },
  {
    "id": 89,
    "emotion": "Success",
    "question": ""
  },
  {
    "id": 90,
    "emotion": "Failure",
    "question": ""
  },
  {
    "id": 91,
    "emotion": "Anger",
    "question": ""
  },
  {
    "id": 92,
    "emotion": "SUPRISE",
    "question":   "When was the last time you were generous, and how did it feel in your body?"
  },
  {
    "id": 93,
    "emotion": "Contempt",
    "question": ""
  },
  {
    "id": 94,
    "emotion": "Disgust",
    "question": ""
  },
  {
    "id": 95,
    "emotion": "Apathy",
    "question": ""
  },
  {
    "id": 96,
    "emotion": "SUPRISE",
    "question":   "When did you smell your favorite scent, and how did that feel in your body?"
  },
  {
    "id": 97,
    "emotion": "Hate",
    "question": ""
  },
  {
    "id": 98,
    "emotion": "Blame",
    "question": ""
  },
  {
    "id": 99,
    "emotion": "Self-Righteousness",
    "question": ""
  },
  {
    "id": 100,
    "emotion": "SUPRISE",
    "question":   "What does hearing one of your favorite songs feel like in your body?"
  },
  {
    "id": 101,
    "emotion": "Pride",
    "question": ""
  },
  {
    "id": 102,
    "emotion": "Hubris",
    "question": ""
  },
  {
    "id": 103,
    "emotion": "Humility",
    "question": ""
  },
  {
    "id": 104,
    "emotion": "SUPRISE",
    "question":   "When was the last time someone complimented you, and how did it feel in your body?"
  },
  {
    "id": 105,
    "emotion": "Self-Entitlement",
    "question": ""
  },
  {
    "id": 106,
    "emotion": "Numbness",
    "question": ""
  },
  {
    "id": 107,
    "emotion": "Regret",
    "question": ""
  },
  {
    "id": 108,
    "emotion": "SUPRISE",
    "question":   "When did you sincerely compliment someone, and how did it feel in your body?"
  },
  {
    "id": 109,
    "emotion": "Uncertainty",
    "question": ""
  },
  {
    "id": 110,
    "emotion": "Hurting",
    "question": ""
  },
  {
    "id": 111,
    "emotion": "Inspiration",
    "question": ""
  },
  {
    "id": 112,
    "emotion": "SUPRISE",
    "question":   "When was the last time you felt whole and enough, and how did that feel in your body?"
  },
  {
    "id": 113,
    "emotion": "Happy",
    "question": ""
  },
  {
    "id": 114,
    "emotion": "Anticipation",
    "question": ""
  },
  {
    "id": 115,
    "emotion": "Being Wronged",
    "question": ""
  },
  {
    "id": 116,
    "emotion": "SUPRISE",
    "question":   "When was the last time you felt fortunate, and how did it feel in your body?"
  },
  {
    "id": 117,
    "emotion": "Anticipating Rejection",
    "question": ""
  },
  {
    "id": 118,
    "emotion": "Being Muzzled",
    "question": ""
  },
  {
    "id": 119,
    "emotion": "Darkness",
    "question": ""
  },
  {
    "id": 120,
    "emotion": "SUPRISE",
    "question":   "When did you feel like a winner, and how did that feel in your body?"
  },
  {
    "id": 121,
    "emotion": "Warmth",
    "question": ""
  },
  {
    "id": 122,
    "emotion": "Cold",
    "question": ""
  },
  {
    "id": 123,
    "emotion": "Blah",
    "question": ""
  },
  {
    "id": 124,
    "emotion": "SUPRISE",
    "question":   "When did you feel like you failed, and how did that feel in your body?"
  },
  {
    "id": 125,
    "emotion": "Victory",
    "question": ""
  },
  {
    "id": 126,
    "emotion": "Getting Caught",
    "question": ""
  },
  {
    "id": 127,
    "emotion": "Hot Flashes",
    "question": ""
  },
  {
    "id": 128,
    "emotion": "SUPRISE",
    "question":   "When did you experience tranquility, and how did that feel in your body?"
  },
  {
    "id": 129,
    "emotion": "Common Humanity",
    "question": ""
  },
  {
    "id": 130,
    "emotion": "Unforgiveness",
    "question": ""
  },
  {
    "id": 131,
    "emotion": "Forgiveness",
    "question": ""
  },
  {
    "id": 132,
    "emotion": "SUPRISE",
    "question":   "When was the last time you felt rejected, and how did that feel in your body?"
  },
  {
    "id": 133,
    "emotion": "Letting Go",
    "question": ""
  },
  {
    "id": 134,
    "emotion": "Criticizing",
    "question": ""
  },
  {
    "id": 135,
    "emotion": "Self-Acceptance",
    "question": ""
  },
  {
    "id": 136,
    "emotion": "SUPRISE",
    "question":   "What have you done recently that excited you, and how did it feel in your body?"
  },
  {
    "id": 137,
    "emotion": "Small",
    "question": ""
  },
  {
    "id": 138,
    "emotion": "Unworthiness",
    "question": ""
  },
  {
    "id": 139,
    "emotion": "Not Enough",
    "question": ""
  },
  {
    "id": 140,
    "emotion": "SUPRISE",
    "question":   "When did you make something beautiful, and how did that feel in your body?"
  },
  {
    "id": 141,
    "emotion": "Unheard",
    "question": ""
  },
  {
    "id": 142,
    "emotion": "Shocked",
    "question": ""
  },
  {
    "id": 143,
    "emotion": "Exhilaration",
    "question": ""
  },
  {
    "id": 144,
    "emotion": "SUPRISE",
    "question":   "When did you eat one of your favorite foods, and how did that feel in your body?"
  },
  {
    "id": 145,
    "emotion": "Wholeness",
    "question": ""
  },
  {
    "id": 146,
    "emotion": "Exhaustion",
    "question": ""
  },
  {
    "id": 147,
    "emotion": "Burnout",
    "question": ""
  },
  {
    "id": 148,
    "emotion": "SUPRISE",
    "question":   "When have you been truly heard, and how did that feel in your body?"
  },
  {
    "id": 149,
    "emotion": "Stupid/Dumb",
    "question": ""
  },
  {
    "id": 150,
    "emotion": "Miserable",
    "question": ""
  },
  {
    "id": 151,
    "emotion": "Suffering",
    "question": ""
  },
  {
    "id": 152,
    "emotion": "SUPRISE",
    "question":   "When did you volunteer for something, and how did it feel in your body?"
  },
  {
    "id": 153,
    "emotion": "Contrition",
    "question": ""
  }
]
"""
