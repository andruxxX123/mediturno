export default [{
  files: ["**/*.js"],
  languageOptions: { ecmaVersion: "latest", sourceType: "module" },
  rules: { "no-undef": "error", "no-unused-vars": "error", "eqeqeq": "error", "no-unreachable": "error", "no-constant-condition":"error", "prefer-const": "error" }
}];

