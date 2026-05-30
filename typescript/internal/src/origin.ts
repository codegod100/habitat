export const normalizeOrigin = (value: string) => {
  if (/^https?:\/\//.test(value)) {
    return value.replace(/\/$/, "");
  }
  return `https://${value}`.replace(/\/$/, "");
};

