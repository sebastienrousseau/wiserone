// Copyright notice and licensing information.
// Copyright © 2024 The Wiser One. All rights reserved.
// SPDX-License-Identifier: Apache-2.0 OR MIT

//! The main function of the program.
//!
//! Calls [`wiserone::run`] to execute the `wiserone` command-line tool.
//!
//! If an error occurs while running [`wiserone::run`], the function
//! prints an error message to standard error and exits the program with
//! a non-zero status code.
fn main() {
    if let Err(err) = wiserone::run() {
        eprintln!("{}", err);
        eprintln!(
            "\nPlease run `wiserone --help` for more information.\n"
        );
        std::process::exit(1);
    }
}
