#[no_mangle]
pub extern "C" fn hello_rust_hardy_ramanujan() -> i32 {
    1729
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_hardy_ramanujan() {
        assert_eq!(hello_rust_hardy_ramanujan(), 1729);
    }
}
