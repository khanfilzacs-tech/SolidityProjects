//SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2;

interface IERC20 {
    function totalSupply() external view returns(uint256);
    function balanceOf(address account) external view returns(uint256);
    function transfer(address recipient, uint256 amount) external returns(bool);

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed tokenOwner, address indexed spender,uint tokens);
}

contract MyToken is IERC20{

    string public name ;
    string public symbol;
    uint public  decimals;
    address admin;

    mapping(address => uint256) balances;
    mapping (address => mapping(address => uint256)) allowed;
    uint256 private totalSupply_;

    constructor(string memory _name, string memory _symbol, uint8 decimal, uint256 _tsupply) {
    totalSupply_ = _tsupply;              // pehle supply set
    balances[msg.sender] = totalSupply_;  // phir balance assign

    name = _name;
    symbol = _symbol;
    decimals = decimal;
    admin = msg.sender;
}

    function totalSupply() public view override returns (uint256){
        return totalSupply_;
    }

    function balanceOf(address tokenOwner) public view override returns(uint256){
        return balances[tokenOwner];
    }

    function transfer(address recipient, uint256 amount) public override returns(bool){
        require(amount <= balances[msg.sender], "Insufficient balance");

        balances[msg.sender] -= amount;
        balances[recipient] += amount;

        emit Transfer(msg.sender, recipient, amount);
        return true;
    }
    modifier onlyAdmin {
            require(msg.sender == admin, "Only admin can mint the tokens");
            _;
        }

    function mint(uint256 _qty) public onlyAdmin returns(uint256){
        totalSupply_ += _qty;
        balances[msg.sender] += _qty;

        return totalSupply_;
    }

    function burn(uint256 _qty) public onlyAdmin returns(uint256){
        require(balances[msg.sender]>= _qty);
        totalSupply_ -= _qty;
        balances[msg.sender] -= _qty;

        return totalSupply_;
    }

    function allowance(address _owner, address _spender) public view returns(uint remaining){
        return allowed[_owner][_spender];
    }

    function approve(address _spender, uint256 _value) public returns(bool success){
        allowed[msg.sender][_spender] = _value;
        emit Approval(msg.sender, _spender, _value);
        return true;
    }

    function transferFrom(address _from, address _to, uint256 _value) public returns(bool success){
        uint256 currentallowance = allowed[_from][msg.sender];
        require(balances[_from] >= _value && currentallowance >= _value);
        balances[_to] += _value;
        balances[_from] -= _value;
        allowed[_from][msg.sender] -= _value; 

        emit Transfer(_from, _to, _value);
        return true;
    }
}
