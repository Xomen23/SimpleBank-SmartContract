// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/*
 * SimpleBank - Jednostavni pametni ugovor za banku
 *
 * Sta moze:
 * - deposit()  - uplati ETH na svoj racun
 * - withdraw() - isplati ETH sa svog racuna
 * - getBalance() - provjeri stanje svog racuna
 */

contract SimpleBank {

    // Svaka adresa (korisnik) ima svoj balans
    // mapping je kao HashMap u Javi: adresa -> broj
    mapping(address => uint256) private balances;

    // Eventi - logovi koji se beleze na blockchainu
    // kao System.out.println ali trajan zapis
    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    // deposit - uplata novca
    // "payable" znaci da funkcija prima ETH
    // msg.sender = adresa koja poziva funkciju (ko uplati)
    // msg.value  = koliko ETH je poslato
    function deposit() public payable {
        require(msg.value > 0, "Mora se poslati vise od 0 ETH");

        balances[msg.sender] += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    // withdraw - isplata novca
    // amount - koliko ETH zelimo da povucemo (u wei, 1 ETH = 10^18 wei)
    function withdraw(uint256 amount) public {
        require(amount > 0, "Iznos mora biti veci od 0");
        require(balances[msg.sender] >= amount, "Nema dovoljno sredstava");

        // Prvo smanjimo balans PA tek onda salji ETH
        // Ovo je vazno - sprecava "reentrancy attack"
        balances[msg.sender] -= amount;

        // Salji ETH nazad korisniku
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Transfer nije uspeo");

        emit Withdrawn(msg.sender, amount);
    }

    // getBalance - provjeri koliko ETH imas na racunu
    // "view" znaci da ne menja stanje (besplatno pozivanje)
    function getBalance() public view returns (uint256) {
        return balances[msg.sender];
    }

    // getTotalBalance - koliko ETH ugovor ukupno cuva
    function getTotalBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
