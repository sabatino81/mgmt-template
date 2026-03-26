/**
 * YAML serializer for mgmt-generator MCP server.
 *
 * Produces output compatible with the Dart `yaml` package parser.
 * No external dependencies — uses only built-in JS primitives.
 *
 * Rules:
 *  - 2-space indentation
 *  - Strings containing special chars are double-quoted
 *  - Color values like "0xFF2D6A4F" are always quoted
 *  - Arrays rendered as "- item" with correct indent
 *  - Maps rendered as "key: value"
 *  - Nested objects and arrays of objects fully supported
 */

// Characters that force a string to be quoted in YAML.
const SPECIAL_RE = /[:{}\[\],&*?|>!%@`#'"\\]|^(true|false|null|yes|no|on|off)$/i;

// Matches Flutter/hex color literals that must stay quoted.
const COLOR_RE = /^0x[0-9A-Fa-f]{8,}$/;

/**
 * Determine whether a string value needs double-quoting.
 */
function needsQuoting(value) {
  if (typeof value !== 'string') return false;
  if (value === '') return true;
  if (COLOR_RE.test(value)) return true;
  if (SPECIAL_RE.test(value)) return true;
  // Leading/trailing whitespace
  if (value !== value.trim()) return true;
  // Starts with a special YAML indicator character
  if ('-?:,[]{}#&*!|>\'"%@`'.includes(value[0])) return true;
  // Purely numeric strings should be quoted to stay strings
  if (/^-?\d+(\.\d+)?$/.test(value)) return true;
  return false;
}

/**
 * Escape a string for safe inclusion inside double quotes.
 */
function escapeString(value) {
  return value
    .replace(/\\/g, '\\\\')
    .replace(/"/g, '\\"')
    .replace(/\n/g, '\\n')
    .replace(/\r/g, '\\r')
    .replace(/\t/g, '\\t');
}

/**
 * Format a scalar value for YAML output.
 */
function formatScalar(value) {
  if (value === null || value === undefined) return 'null';
  if (typeof value === 'boolean') return value ? 'true' : 'false';
  if (typeof value === 'number') return String(value);
  if (typeof value === 'string') {
    if (needsQuoting(value)) {
      return `"${escapeString(value)}"`;
    }
    return value;
  }
  return String(value);
}

/**
 * Check whether a value is a plain object (not an array or null).
 */
function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

/**
 * Serialize a value to YAML lines.
 *
 * @param {*}      value   - The value to serialize.
 * @param {number} indent  - Current indentation level (number of spaces).
 * @param {string[]} lines - Accumulator for output lines.
 */
function serializeValue(value, indent, lines) {
  const pad = ' '.repeat(indent);

  if (Array.isArray(value)) {
    if (value.length === 0) {
      // Empty array — represented as flow style
      lines.push('[]');
      return;
    }
    for (const item of value) {
      if (isPlainObject(item)) {
        // First key of the object sits on the same line as the dash.
        const keys = Object.keys(item);
        if (keys.length === 0) {
          lines.push(`${pad}- {}`);
        } else {
          const firstKey = keys[0];
          const firstVal = item[firstKey];
          if (isPlainObject(firstVal) || Array.isArray(firstVal)) {
            // Complex first value — put key on dash line, value indented below.
            lines.push(`${pad}- ${firstKey}:`);
            serializeValue(firstVal, indent + 4, lines);
          } else {
            lines.push(`${pad}- ${firstKey}: ${formatScalar(firstVal)}`);
          }
          // Remaining keys are indented to align with the first key (2 past the dash).
          for (let i = 1; i < keys.length; i++) {
            const key = keys[i];
            const val = item[key];
            if (isPlainObject(val) || Array.isArray(val)) {
              lines.push(`${pad}  ${key}:`);
              serializeValue(val, indent + 4, lines);
            } else {
              lines.push(`${pad}  ${key}: ${formatScalar(val)}`);
            }
          }
        }
      } else if (Array.isArray(item)) {
        // Nested array — dash then sub-items indented.
        lines.push(`${pad}-`);
        serializeValue(item, indent + 2, lines);
      } else {
        lines.push(`${pad}- ${formatScalar(item)}`);
      }
    }
    return;
  }

  if (isPlainObject(value)) {
    const keys = Object.keys(value);
    if (keys.length === 0) {
      lines.push('{}');
      return;
    }
    for (const key of keys) {
      const val = value[key];
      if (isPlainObject(val) || Array.isArray(val)) {
        lines.push(`${pad}${key}:`);
        serializeValue(val, indent + 2, lines);
      } else {
        lines.push(`${pad}${key}: ${formatScalar(val)}`);
      }
    }
    return;
  }

  // Scalar at the top level (unusual but handled).
  lines.push(`${pad}${formatScalar(value)}`);
}

/**
 * Convert a JavaScript object to a YAML string.
 *
 * @param {*} obj - The value to serialize.
 * @returns {string} A YAML-formatted string.
 */
export function toYaml(obj) {
  const lines = [];
  serializeValue(obj, 0, lines);
  return lines.join('\n') + '\n';
}

/**
 * Insert a blank line between top-level keys for readability.
 * Only affects top-level map entries; nested content is left as-is.
 *
 * @param {string} yaml - Raw YAML string from toYaml().
 * @returns {string} YAML with blank lines between top-level sections.
 */
export function toYamlPretty(obj) {
  const lines = [];
  serializeValue(obj, 0, lines);

  const result = [];
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    // Insert blank line before a top-level key (no leading space) that isn't the first line.
    if (i > 0 && line.length > 0 && line[0] !== ' ' && line[0] !== '-') {
      result.push('');
    }
    result.push(line);
  }
  return result.join('\n') + '\n';
}
