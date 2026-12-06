package main

import "core:container/bit_array"
import "core:container/intrusive/list"
import "core:container/pool"
import "core:fmt"
import "core:strings"

Append :: distinct u8
Multiply :: distinct u8
Divide :: distinct u8
Swap :: struct {
	from: u8,
	to:   u8,
}
Octal :: struct {}
Bksp :: struct {}

Command :: union {
	Append,
	Multiply,
	Divide,
	Swap,
	Octal,
	Bksp,
}

Node :: struct {
	value:     int,
	link:      list.Node,
	pool_next: ^Node,
}

MAX_NUMBER :: 10000

main :: proc() {
	input := string(#load("../../input/day5"))

	cmds: [dynamic]Command
	for button in strings.fields_iterator(&input) {
		append(&cmds, command_parse(button))
	}

	seen: bit_array.Bit_Array
	bit_array.init(&seen, MAX_NUMBER) or_else panic("bit_array init")
	number := 0
	for cmd1 in cmds {
		for cmd2 in cmds {
			for cmd3 in cmds {
				number = 0
				command_apply(cmd1, &number)
				command_apply(cmd2, &number)
				command_apply(cmd3, &number)
				bit_array.set(&seen, number)
			}
		}
	}

	part1 := 0
	for i in 0 ..< MAX_NUMBER {
		if bit_array.get(&seen, i) {
			part1 += i
		}
	}

	bit_array.clear(&seen)
	queue: list.List
	mem_pool: pool.Pool(Node)
	pool.init(&mem_pool, "pool_next") or_else panic("pool init")

	bit_array.set(&seen, 0)
	zero := pool.get(&mem_pool) or_else panic("get")
	zero.value = 0
	list.push_back(&queue, &zero.link)

	part2 := 0
	for {
		head := list.pop_front(&queue)
		if head == nil {
			break
		}

		display := container_of(head, Node, "link")
		defer pool.put(&mem_pool, display)

		for cmd in cmds {
			number = display.value
			command_apply(cmd, &number)

			if number > 9999 || bit_array.get(&seen, number) {
				continue
			}

			bit_array.set(&seen, number)

			node := pool.get(&mem_pool) or_else panic("get")
			node.value = number
			list.push_back(&queue, &node.link)

			part2 += number
		}
	}

	fmt.println("part 1:", part1)
	fmt.println("part 2:", part2)
}

command_parse :: proc(button: string) -> Command {
	str := strings.trim(button, "[]")

	cmd: Command
	if (str == "bksp") {
		cmd = Bksp{}
	} else if str == "oct" {
		cmd = Octal{}
	} else if str[0] == '*' {
		cmd = Multiply(str[1] - '0')
	} else if str[0] == '/' {
		cmd = Divide(str[1] - '0')
	} else if strings.contains(str, "->") {
		cmd = Swap{str[0] - '0', str[3] - '0'}
	} else {
		cmd = Append(str[0] - '0')
	}

	return cmd
}

command_apply :: proc(cmd: Command, display: ^int) {
	switch op in cmd {
	case Append:
		display^ *= 10
		display^ += int(op)
	case Multiply:
		display^ *= int(op)
	case Divide:
		display^ /= int(op)
	case Swap:
		remaining := display^
		result := 0
		place := 1

		for {
			digit := remaining % 10
			replace := digit
			if digit == int(op.from) {
				replace = int(op.to)
			}
			result += replace * place

			remaining /= 10
			place *= 10

			if remaining == 0 {
				break
			}
		}

		display^ = result
	case Octal:
		remaining := display^
		result := 0
		place := 1

		for remaining != 0 {
			digit := remaining % 8
			result += digit * place
			remaining /= 8
			place *= 10
		}

		display^ = result
	case Bksp:
		display^ /= 10
	}
}
