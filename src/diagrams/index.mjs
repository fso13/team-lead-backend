import { architecturalDiagrams } from "./architectural.mjs";
import { creationalDiagrams } from "./creational.mjs";
import { structuralDiagrams } from "./structural.mjs";
import { behavioralDiagrams } from "./behavioral.mjs";
import { microservicesDiagrams } from "./microservices.mjs";

export const diagrams = {
  ...architecturalDiagrams,
  ...creationalDiagrams,
  ...structuralDiagrams,
  ...behavioralDiagrams,
  ...microservicesDiagrams,
};
