uniffi::setup_scaffolding!();

#[must_use]
#[uniffi::export]
pub fn greet(name: &str) -> String {
    format!("Hola {name}, desde Rust!")
}

#[must_use]
#[uniffi::export]
pub fn fibonacci(n: u32) -> u64 {
    let (mut a, mut b) = (0u64, 1u64);
    for _ in 0..n {
        let next = a.saturating_add(b);
        a = b;
        b = next;
    }
    a
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn greet_works() {
        assert_eq!(greet("Mundo"), "Hola Mundo, desde Rust!");
    }

    #[test]
    fn fib_works() {
        assert_eq!(fibonacci(10), 55);
    }
}
