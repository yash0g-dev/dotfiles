local CONCEPTS = {
	toCheck = "floyd and hare cycle detection and meeting point finding",
}
--
-- ============================================
--  MISTAKE LOG
-- ============================================

-- 1. LOOPS: make sure they end
-- In every while loop with a condition, check that the value is
-- incrementing or decrementing toward the exit, so the loop ends.
-- After one iteration, am I closer to stopping?
local loops = {
	bad = "while (start < end) { ... }  // no start++ / end--",
	good = "while (start < end) { ...; start++; end--; }",
}

-- 2. VECTOR: size constructor + push_back
-- vector<int> list(n); initializes the list with n zeros,
-- so push_back(3) lands AFTER them: [0, 0, ..., 0 (n times), 3]
local vector = {
	bad = "vector<int> v(n); v.push_back(x);",
	good1 = "vector<int> v;    v.push_back(x);",
	good2 = "vector<int> v(n); v[i] = x;",
}

-- 3. OUTPUT FORMAT
-- Print exactly what the problem asks: YES/NO, not 1/0.
-- One answer per test case, no extra values.

-- 4. BEFORE SUBMITTING
local checklist = {
	"read the output format",
	"check the vector size",
	"dry-run the smallest case (n = 1)",
	"do all loops move toward their exit?",
}

-- 5. FUN FACT: VECTOR CONSTRUCTORS
-- vector<int> has different constructors depending on argument types.
--
-- SIZE + INITIAL VALUE:
-- vector<int> v(3, 7);  // [7, 7, 7]
-- First argument = number of elements
-- Second argument = value to initialize each element with
--
-- ITERATOR RANGE:
-- NOTE:
-- vector<int> n = {10, 20, 30, 40};
-- vector<int> v(n.begin(), n.begin() + 2);  // [10, 20]
-- Copies elements in the half-open range [first, last).
-- The ending iterator is EXCLUDED.
--
-- REMEMBER:
-- NOTE:
-- vector<int> v(n);       // n elements, initialized to 0
-- vector<int> v(n, x);    // n copies of x
-- vector<int> v(first, last); // copies an iterator range
-- vector<int> x = vector<int>(v.being(),v.begin()+k) -- crates a new vector of k size
--
--
-- This is constructor overloading, NOT typecasting.
-- C++ selects the constructor based on argument types.
-- Also, push_back() APPENDS; it does not fill existing slots.
local fun_fact = {
	size_value = "vector<int> v(3, 7);  // [7, 7, 7]",
	iterator_range = "vector<int> v(a.begin(), a.begin() + k);  // first k elements",
	key_rule = "Range is [first, last): last is excluded.",
	reminder = "Constructor creates the vector; assignment replaces existing contents.",
}
--TODO: add the next mistake here
--
