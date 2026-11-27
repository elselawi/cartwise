export class KeyError extends Error {
  constructor(message = 'The house OpenRouter key was rejected') {
    super(message);
    this.name = 'KeyError';
  }
}

export class CreditsError extends KeyError {
  constructor(message = 'The house OpenRouter key is out of credit') {
    super(message);
    this.name = 'CreditsError';
  }
}

export class BudgetError extends Error {
  constructor(message = 'The house AI budget is exhausted') {
    super(message);
    this.name = 'BudgetError';
  }
}

export class TransientError extends Error {
  constructor(message = 'Temporary AI failure') {
    super(message);
    this.name = 'TransientError';
  }
}

export class InvalidOutputError extends Error {
  constructor(message = 'The model returned invalid output') {
    super(message);
    this.name = 'InvalidOutputError';
  }
}

export class JevUnavailableError extends Error {
  constructor(message = 'Jev is unavailable') {
    super(message);
    this.name = 'JevUnavailableError';
  }
}

export class SafetyError extends Error {
  constructor(message = 'Blocked for safety') {
    super(message);
    this.name = 'SafetyError';
  }
}
